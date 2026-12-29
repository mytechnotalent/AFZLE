# Week 50a: Every Line and Every Step in GDB

This is the second notebook of [Week 50](WEEK050.md), *Pages: Virtual Memory and mmap*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `parts.asm`: the source code

```nasm
;
; FILE: parts.asm
;
; DESCRIPTION:
; Cuts an address into its five parts.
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
Address:
  dq        0x7FF612345678                                      ; address to cut
Text:
  db        "table %d: entry %3d", 10, 0                        ; line for one table
Text_Rest:
  db        "place in the page: %d", 10, 0                      ; last line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Does what the processor does for every access.
;
; @details Four times 9 bits choose an entry. The last 12 bits stay.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       rbx, [Address]                                      ; load the address
  shl       rbx, 16                                             ; throw the highest 16 bits away
  mov       r12d, 4                                             ; begin with table 4
.main_Next:
  mov       rdx, rbx                                            ; copy the address
  shr       rdx, 55                                             ; keep the highest 9 bits
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, r12d                                           ; load the number of the table
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  shl       rbx, 9                                              ; the next 9 bits come to the top
  dec       r12d                                                ; go to the next table
  jnz       .main_Next                                          ; repeat for all four
.main_Rest:
  lea       rdi, [Text_Rest]                                    ; load address of the line
  mov       rsi, rbx                                            ; copy what is left
  shr       rsi, 52                                             ; keep the last 12 bits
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
| 23       | `Address:`                                                | A name for the memory that follows. In the code, `Address` is the address of its first byte, and `[Address]` is what lies there. |
| 24       | `dq 0x7FF612345678`                                       | It writes a number into memory. `dq` means 8 bytes for each number. |
| 25       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "table %d: entry %3d", 10, 0`                         | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Rest:`                                              | A name for the memory that follows. In the code, `Text_Rest` is the address of its first byte, and `[Text_Rest]` is what lies there. |
| 28       | `db "place in the page: %d", 10, 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                                                   | The function `main` begins here. What it does: Does what the processor does for every access. |
| 45       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 48       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 49       | `mov rbx, [Address]`                                      | It goes to the memory at the place that is called `Address`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 50       | `shl rbx, 16`                                             | It moves all bits of `rbx` 16 places to the left. Zeros come in at the right. That is the same as multiplying by 65536. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 51       | `mov r12d, 4`                                             | It puts the number 4 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 52       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 53       | `mov rdx, rbx`                                            | It copies the number in `rbx` into `rdx`. `rbx` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 54       | `shr rdx, 55`                                             | It moves all bits of `rdx` 55 places to the right. Zeros come in at the left. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 55       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 56       | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 57       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 58       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 59       | `shl rbx, 9`                                              | It moves all bits of `rbx` 9 places to the left. Zeros come in at the right. That is the same as multiplying by 512. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 60       | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 61       | `jnz .main_Next`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 62       | `.main_Rest:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Rest`. |
| 63       | `lea rdi, [Text_Rest]`                                    | It works out the address of `Text_Rest` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `mov rsi, rbx`                                            | It copies the number in `rbx` into `rsi`. `rbx` keeps its number, the old number in `rsi` is gone. No flag changes. |
| 65       | `shr rsi, 52`                                             | It moves all bits of `rsi` 52 places to the right. Zeros come in at the left. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 66       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 67       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 69       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 70       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 71       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 72       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 73       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 79       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `parts` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK050
$ nasm -f elf64 parts.asm
$ gcc parts.o -o parts
$ gdb -q ./parts
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 50 parts
```

#### Step 1 of 52, line 46: `push rbx`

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
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 52, line 47: `push r12`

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
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c0` becomes `0x7fffffffe9b8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 3 of 52, line 48: `sub rsp, 8`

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
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555143` and is now `0x555555555147`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 52, line 49: `mov rbx, [Address]`

*load the address*

```text
(gdb) x/i $rip
=> 0x555555555147 <main+7>:    mov    rbx,QWORD PTR [rip+0x2ec2]        # 0x555555558010
(gdb) x/8xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x7ff612345678     140694844102264        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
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
(gdb) x/8xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Address`. It copies 8 bytes from the memory at `[Address]` into `rbx`. The number is `0x7ff612345678`. Before, `rbx` held `0`. That old number is gone now. The memory at `[Address]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x7ff612345678`. `rip` was `0x555555555147` and is now `0x55555555514e`. The instruction is 7 bytes long (`48 8b 1d c2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Address`): `78 56 34 12 f6 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ff612345678`.

#### Step 5 of 52, line 50: `shl rbx, 16`

*throw the highest 16 bits away*

```text
(gdb) x/i $rip
=> 0x55555555514e <main+14>:    shl    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x7ff6123456780000 9220577303085973504    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555152     <main+18>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rbx` 16 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0111 1111 1111 0110 0001 0010 0011 0100 0101 0110 0111 1000 before = 0x7ff6123456780111 1111 1111 0110 0001 0010 0011 0100 0101 0110 0111 1000 0000 0000 0000 0000 after = 0x7ff6123456780000`
- **Registers:**  `rbx` was `0x7ff612345678` and is now `0x7ff6123456780000`. `rip` was `0x55555555514e` and is now `0x555555555152`. The instruction is 4 bytes long (`48 c1 e3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 52, line 51: `mov r12d, 4`

*begin with table 4*

```text
(gdb) x/i $rip
=> 0x555555555152 <main+18>:    mov    r12d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7ff6123456780000 9220577303085973504    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960      * r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555158     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `4` into `r12d`. That fills 4 bytes. Before, `r12d` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x4`. `rip` was `0x555555555152` and is now `0x555555555158`. The instruction is 6 bytes long (`41 bc 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 52, line 53: `mov rdx, rbx`

*copy the address*

```text
(gdb) x/i $rip
=> 0x555555555158 <main.main_Next>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7ff6123456780000 9220577303085973504    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x7ff6123456780000 9220577303085973504    r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515b     <main.main_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x7ff6123456780000`. Before, `rdx` held `0x7fffffffeb08`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x7ff6123456780000`. `rip` was `0x555555555158` and is now `0x55555555515b`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 52, line 54: `shr rdx, 55`

*keep the highest 9 bits*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Next+3>:    shr    rdx,0x37
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7ff6123456780000 9220577303085973504    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0xff               255                    r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rdx` 55 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0111 1111 1111 0110 0001 0010 0011 0100 0101 0110 0111 1000 0000 0000 0000 0000 before = 0x7ff61234567800000000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 1111 1111 after = 255`
- **Registers:**  `rdx` was `0x7ff6123456780000` and is now `0xff`. `rip` was `0x55555555515b` and is now `0x55555555515f`. The instruction is 4 bytes long (`48 c1 ea 37`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 52, line 55: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Next+7>:    lea    rdi,[rip+0x2eb2]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7ff6123456780000 9220577303085973504    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0xff               255                    r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555166     <main.main_Next+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558018`. `rip` was `0x55555555515f` and is now `0x555555555166`. The instruction is 7 bytes long (`48 8d 3d b2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 52, line 56: `mov esi, r12d`

*load the number of the table*

```text
(gdb) x/i $rip
=> 0x555555555166 <main.main_Next+14>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7ff6123456780000 9220577303085973504    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0xff               255                    r12 0x4                4                      es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555169     <main.main_Next+17>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `4`. Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x4`. `rip` was `0x555555555166` and is now `0x555555555169`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 52, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7ff6123456780000 9220577303085973504    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0xff               255                    r12 0x4                4                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516b     <main.main_Next+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 52, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next+19>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r9  0x0                0                      cs     0x33               51
  rbx 0x7ff6123456780000 9220577303085973504  * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+24>   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0xff` and is now `0x0`. `rsi` was `0x4` and is now `0x2`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555516b` and is now `0x555555555170`. The instruction is 5 bytes long (`e8 c0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 52, line 59: `shl rbx, 9`

*the next 9 bits come to the top*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+24>:    shl    rbx,0x9
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
* rbx 0xec2468acf0000000 -1430903689626779648   r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555174     <main.main_Next+28>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rbx` 9 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0111 1111 1111 0110 0001 0010 0011 0100 0101 0110 0111 1000 0000 0000 0000 0000 before = 0x7ff61234567800001110 1100 0010 0100 0110 1000 1010 1100 1111 0000 0000 0000 0000 0000 0000 0000 after = 0xec2468acf0000000`
- **Registers:**  `rbx` was `0x7ff6123456780000` and is now `0xec2468acf0000000`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`48 c1 e3 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` `AF=0` **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 52, line 60: `dec r12d`

*go to the next table*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xec2468acf0000000 -1430903689626779648   r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x3                3                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Next+31>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r12` was `0x4` and is now `0x3`. `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 1. `dec` never touches it. Now: `CF=1` `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 52, line 61: `jnz .main_Next`

*repeat for all four*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+31>:    jne    0x555555555158 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xec2468acf0000000 -1430903689626779648   r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555158     <main.main_Next>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555177` and is now `0x555555555158`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 52, line 53: `mov rdx, rbx`

*copy the address*

```text
(gdb) x/i $rip
=> 0x555555555158 <main.main_Next>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xec2468acf0000000 -1430903689626779648   r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0xec2468acf0000000 -1430903689626779648   r12 0x3                3                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515b     <main.main_Next+3>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0xec2468acf0000000`. Before, `rdx` held `0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0xec2468acf0000000`. `rip` was `0x555555555158` and is now `0x55555555515b`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 52, line 54: `shr rdx, 55`

*keep the highest 9 bits*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Next+3>:    shr    rdx,0x37
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xec2468acf0000000 -1430903689626779648   r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x1d8              472                    r12 0x3                3                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515f     <main.main_Next+7>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rdx` 55 places to the right. Zeros come in at the left side. Every place to the right halves the number. `1110 1100 0010 0100 0110 1000 1010 1100 1111 0000 0000 0000 0000 0000 0000 0000 before = 0xec2468acf00000000000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0001 1101 1000 after = 472`
- **Registers:**  `rdx` was `0xec2468acf0000000` and is now `0x1d8`. `rip` was `0x55555555515b` and is now `0x55555555515f`. The instruction is 4 bytes long (`48 c1 ea 37`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 52, line 55: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Next+7>:    lea    rdi,[rip+0x2eb2]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xec2468acf0000000 -1430903689626779648   r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1d8              472                    r12 0x3                3                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555166     <main.main_Next+14>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558018`. `rip` was `0x55555555515f` and is now `0x555555555166`. The instruction is 7 bytes long (`48 8d 3d b2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 52, line 56: `mov esi, r12d`

*load the number of the table*

```text
(gdb) x/i $rip
=> 0x555555555166 <main.main_Next+14>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xec2468acf0000000 -1430903689626779648   r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1d8              472                    r12 0x3                3                      es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555169     <main.main_Next+17>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `3`. Before, `esi` held `2`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2` and is now `0x3`. `rip` was `0x555555555166` and is now `0x555555555169`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 52, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xec2468acf0000000 -1430903689626779648   r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1d8              472                    r12 0x3                3                      es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516b     <main.main_Next+19>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 19 (in hex `0x13`).
- **Registers:**  `rax` was `0x13` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 52, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next+19>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xec2468acf0000000 -1430903689626779648 * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rdx` was `0x1d8` and is now `0x0`. `rsi` was `0x3` and is now `0x7fffffffe801`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `r8` was `0xa` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555516b` and is now `0x555555555170`. The instruction is 5 bytes long (`e8 c0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 52, line 59: `shl rbx, 9`

*the next 9 bits come to the top*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+24>:    shl    rbx,0x9
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
* rbx 0x48d159e000000000 5247073859470884864    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555174     <main.main_Next+28>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rbx` 9 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `1110 1100 0010 0100 0110 1000 1010 1100 1111 0000 0000 0000 0000 0000 0000 0000 before = 0xec2468acf00000000100 1000 1101 0001 0101 1001 1110 0000 0000 0000 0000 0000 0000 0000 0000 0000 after = 0x48d159e000000000`
- **Registers:**  `rbx` was `0xec2468acf0000000` and is now `0x48d159e000000000`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`48 c1 e3 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 52, line 60: `dec r12d`

*go to the next table*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x48d159e000000000 5247073859470884864    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Next+31>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r12` was `0x3` and is now `0x2`. `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 52, line 61: `jnz .main_Next`

*repeat for all four*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+31>:    jne    0x555555555158 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x48d159e000000000 5247073859470884864    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555158     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555177` and is now `0x555555555158`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 52, line 53: `mov rdx, rbx`

*copy the address*

```text
(gdb) x/i $rip
=> 0x555555555158 <main.main_Next>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x48d159e000000000 5247073859470884864    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x48d159e000000000 5247073859470884864    r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515b     <main.main_Next+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x48d159e000000000`. Before, `rdx` held `0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0x48d159e000000000`. `rip` was `0x555555555158` and is now `0x55555555515b`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 52, line 54: `shr rdx, 55`

*keep the highest 9 bits*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Next+3>:    shr    rdx,0x37
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x48d159e000000000 5247073859470884864    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x91               145                    r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rdx` 55 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0100 1000 1101 0001 0101 1001 1110 0000 0000 0000 0000 0000 0000 0000 0000 0000 before = 0x48d159e0000000000000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 1001 0001 after = 145`
- **Registers:**  `rdx` was `0x48d159e000000000` and is now `0x91`. `rip` was `0x55555555515b` and is now `0x55555555515f`. The instruction is 4 bytes long (`48 c1 ea 37`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 52, line 55: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Next+7>:    lea    rdi,[rip+0x2eb2]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x48d159e000000000 5247073859470884864    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x91               145                    r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555166     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558018`. `rip` was `0x55555555515f` and is now `0x555555555166`. The instruction is 7 bytes long (`48 8d 3d b2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 52, line 56: `mov esi, r12d`

*load the number of the table*

```text
(gdb) x/i $rip
=> 0x555555555166 <main.main_Next+14>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x48d159e000000000 5247073859470884864    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x91               145                    r12 0x2                2                      es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555169     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `2`. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x2`. `rip` was `0x555555555166` and is now `0x555555555169`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 52, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x48d159e000000000 5247073859470884864    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x91               145                    r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516b     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 19 (in hex `0x13`).
- **Registers:**  `rax` was `0x13` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 52, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next+19>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x48d159e000000000 5247073859470884864    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rdx` was `0x91` and is now `0x0`. `rsi` was `0x2` and is now `0x7fffffffe801`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `rip` was `0x55555555516b` and is now `0x555555555170`. The instruction is 5 bytes long (`e8 c0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 52, line 59: `shl rbx, 9`

*the next 9 bits come to the top*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+24>:    shl    rbx,0x9
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
* rbx 0xa2b3c00000000000 -6722818712501485568   r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555174     <main.main_Next+28>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rbx` 9 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0100 1000 1101 0001 0101 1001 1110 0000 0000 0000 0000 0000 0000 0000 0000 0000 before = 0x48d159e0000000001010 0010 1011 0011 1100 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 after = 0xa2b3c00000000000`
- **Registers:**  `rbx` was `0x48d159e000000000` and is now `0xa2b3c00000000000`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`48 c1 e3 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` `AF=0` **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 52, line 60: `dec r12d`

*go to the next table*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xa2b3c00000000000 -6722818712501485568   r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Next+31>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 1. `dec` never touches it. Now: `CF=1` **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 52, line 61: `jnz .main_Next`

*repeat for all four*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+31>:    jne    0x555555555158 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xa2b3c00000000000 -6722818712501485568   r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555158     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555177` and is now `0x555555555158`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 52, line 53: `mov rdx, rbx`

*copy the address*

```text
(gdb) x/i $rip
=> 0x555555555158 <main.main_Next>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xa2b3c00000000000 -6722818712501485568   r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0xa2b3c00000000000 -6722818712501485568   r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515b     <main.main_Next+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0xa2b3c00000000000`. Before, `rdx` held `0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0xa2b3c00000000000`. `rip` was `0x555555555158` and is now `0x55555555515b`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 52, line 54: `shr rdx, 55`

*keep the highest 9 bits*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Next+3>:    shr    rdx,0x37
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xa2b3c00000000000 -6722818712501485568   r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x145              325                    r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rdx` 55 places to the right. Zeros come in at the left side. Every place to the right halves the number. `1010 0010 1011 0011 1100 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 before = 0xa2b3c000000000000000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0001 0100 0101 after = 325`
- **Registers:**  `rdx` was `0xa2b3c00000000000` and is now `0x145`. `rip` was `0x55555555515b` and is now `0x55555555515f`. The instruction is 4 bytes long (`48 c1 ea 37`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 52, line 55: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Next+7>:    lea    rdi,[rip+0x2eb2]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xa2b3c00000000000 -6722818712501485568   r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x145              325                    r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555166     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558018`. `rip` was `0x55555555515f` and is now `0x555555555166`. The instruction is 7 bytes long (`48 8d 3d b2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 52, line 56: `mov esi, r12d`

*load the number of the table*

```text
(gdb) x/i $rip
=> 0x555555555166 <main.main_Next+14>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xa2b3c00000000000 -6722818712501485568   r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x145              325                    r12 0x1                1                      es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555169     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `1`. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x1`. `rip` was `0x555555555166` and is now `0x555555555169`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 52, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xa2b3c00000000000 -6722818712501485568   r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x145              325                    r12 0x1                1                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516b     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 19 (in hex `0x13`).
- **Registers:**  `rax` was `0x13` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 52, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next+19>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xa2b3c00000000000 -6722818712501485568   r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rdx` was `0x145` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe801`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `rip` was `0x55555555516b` and is now `0x555555555170`. The instruction is 5 bytes long (`e8 c0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 52, line 59: `shl rbx, 9`

*the next 9 bits come to the top*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+24>:    shl    rbx,0x9
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
* rbx 0x6780000000000000 7457960982925541376    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555174     <main.main_Next+28>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10a07            [ CF PF IF OF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rbx` 9 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `1010 0010 1011 0011 1100 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 before = 0xa2b3c000000000000110 0111 1000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 after = 0x6780000000000000`
- **Registers:**  `rbx` was `0xa2b3c00000000000` and is now `0x6780000000000000`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`48 c1 e3 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` **`OF=1`**
- **Memory:** This step does not touch the memory.

#### Step 41 of 52, line 60: `dec r12d`

*go to the next table*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x6780000000000000 7457960982925541376    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Next+31>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10247            [ CF PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. It was 1 before. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 1. `dec` never touches it. Now: `CF=1` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 42 of 52, line 61: `jnz .main_Next`

*repeat for all four*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+31>:    jne    0x555555555158 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x6780000000000000 7457960982925541376    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555179     <main.main_Rest>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10247            [ CF PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555177` and is now `0x555555555179`. The instruction is 2 bytes long (`75 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 52, line 63: `lea rdi, [Text_Rest]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Rest>:    lea    rdi,[rip+0x2ead]        # 0x55555555802d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x6780000000000000 7457960982925541376    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555802d     93824992247853         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555180     <main.main_Rest+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10247            [ CF PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555802d` goes into `rdi`. This is the address of `Text_Rest`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555802d`. `rip` was `0x555555555179` and is now `0x555555555180`. The instruction is 7 bytes long (`48 8d 3d ad 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 52, line 64: `mov rsi, rbx`

*copy what is left*

```text
(gdb) x/i $rip
=> 0x555555555180 <main.main_Rest+7>:    mov    rsi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x6780000000000000 7457960982925541376    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x6780000000000000 7457960982925541376    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802d     93824992247853         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555183     <main.main_Rest+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10247            [ CF PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rsi`. The number is `0x6780000000000000`. Before, `rsi` held `0x7fffffffe801`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x6780000000000000`. `rip` was `0x555555555180` and is now `0x555555555183`. The instruction is 3 bytes long (`48 89 de`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 52, line 65: `shr rsi, 52`

*keep the last 12 bits*

```text
(gdb) x/i $rip
=> 0x555555555183 <main.main_Rest+10>:    shr    rsi,0x34
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x6780000000000000 7457960982925541376    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x678              1656                   r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802d     93824992247853         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555187     <main.main_Rest+14>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rsi` 52 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0110 0111 1000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 before = 0x67800000000000000000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0110 0111 1000 after = 1656`
- **Registers:**  `rsi` was `0x6780000000000000` and is now `0x678`. `rip` was `0x555555555183` and is now `0x555555555187`. The instruction is 4 bytes long (`48 c1 ee 34`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 52, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Rest+14>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x6780000000000000 7457960982925541376    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x678              1656                   r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802d     93824992247853         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555189     <main.main_Rest+16>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 19 (in hex `0x13`).
- **Registers:**  `rax` was `0x13` and is now `0x0`. `rip` was `0x555555555187` and is now `0x555555555189`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 52, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Rest+16>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555518e
(gdb) continue
(gdb) info registers
* rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x6780000000000000 7457960982925541376    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518e     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x18`. `rsi` was `0x678` and is now `0x7fffffffe801`. `rdi` was `0x55555555802d` and is now `0x7fffffffe7d0`. `rip` was `0x555555555189` and is now `0x55555555518e`. The instruction is 5 bytes long (`e8 a2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 48 of 52, line 69: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x6780000000000000 7457960982925541376    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555190     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 24 (in hex `0x18`).
- **Registers:**  `rax` was `0x18` and is now `0x0`. `rip` was `0x55555555518e` and is now `0x555555555190`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 52, line 70: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555190 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x6780000000000000 7457960982925541376    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555194     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555190` and is now `0x555555555194`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 50 of 52, line 71: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555194 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x6780000000000000 7457960982925541376    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555196     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9b8` becomes `0x7fffffffe9c0`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `r12` was `0x0` and is now `0x7fffffffeaf8`. `rip` was `0x555555555194` and is now `0x555555555196`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 51 of 52, line 72: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555197     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x6780000000000000` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555196` and is now `0x555555555197`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 52, line 73: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555197 <main.main_Pop_Registers+9>:    ret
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
0x7fffffffea00:    0x0000000000000000    0xed4493864bb9c87c
(gdb) x/52xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x555555558018:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x555555558020:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x555555558028:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x555555558030:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x555555558038:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x555555558040:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555197` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `page.asm`: the source code

```nasm
;
; FILE: page.asm
;
; DESCRIPTION:
; Asks the system for memory and gives it back.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern mmap                                                     ; gives pages of memory
extern munmap                                                   ; gives pages back
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

PAGE                          equ 4096                          ; bytes of one page
READ_WRITE                    equ 3                             ; reading and writing are allowed
PRIVATE                       equ 0x22                          ; belongs to us, and to no file

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "first %d, last %d, rest of the address %d", 10, 0  ; line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks the system for memory.
;
; @details The memory is empty: every byte is 0.
;
; @param   edi  how many bytes
; @retval  rax  address of the first page
;
Get_Pages:
.Get_Pages_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       esi, edi                                            ; place 2: how many bytes
  xor       edi, edi                                            ; place 1: any address is good
  mov       edx, READ_WRITE                                     ; place 3: what is allowed
  mov       ecx, PRIVATE                                        ; place 4: what kind of memory
  mov       r8d, -1                                             ; place 5: no file
  xor       r9d, r9d                                            ; place 6: begin at 0
  call      mmap wrt ..plt                                      ; ask Linux
.Get_Pages_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Gives pages back to the system.
;
; @details After that the addresses belong to nobody.
;
; @param   rdi  address of the first page
; @param   esi  how many bytes
; @retval  None
;
Free_Pages:
.Free_Pages_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  call      munmap wrt ..plt                                    ; tell Linux
.Free_Pages_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Uses one page.
;
; @details An address of a page always ends with 000 in hex.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       edi, PAGE                                           ; load the size of one page
  call      Get_Pages                                           ; ask for it
  mov       rbx, rax                                            ; keep the address
  mov       dword [rbx], 42                                     ; use the first four bytes
  mov       dword [rbx+PAGE-4], 99                              ; use the last four bytes
  mov       ecx, ebx                                            ; load the lower half of it
  and       ecx, PAGE-1                                         ; keep the lowest 12 bits
  mov       esi, [rbx]                                          ; load the first number
  mov       edx, [rbx+PAGE-4]                                   ; load the last number
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  mov       rdi, rbx                                            ; load the address
  mov       esi, PAGE                                           ; load the size
  call      Free_Pages                                          ; give it back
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
| 14       | `extern mmap`                                             | `mmap` is not in this file. The linker finds it in a library. |
| 15       | `extern munmap`                                           | `munmap` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `PAGE equ 4096`                                           | It gives a number a name: `PAGE` means `4096` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 21       | `READ_WRITE equ 3`                                        | It gives a number a name: `READ_WRITE` means `3` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `PRIVATE equ 0x22`                                        | It gives a number a name: `PRIVATE` means `0x22` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 30       | `db "first %d, last %d, rest of the address %d", 10, 0`   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 36       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 46       | `Get_Pages:`                                              | The function `Get_Pages` begins here. What it does: Asks the system for memory. |
| 47       | `.Get_Pages_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Get_Pages_Push_Registers`. |
| 48       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 49       | `mov esi, edi`                                            | It copies the number in `edi` into `esi`. `edi` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 50       | `xor edi, edi`                                            | It compares `edi` with itself, bit by bit. Equal bits give 0, so `edi` becomes 0. This is the short way to write 0 into a register. Writing to `edi` sets the upper half of `rdi` to 0. ZF becomes 1. |
| 51       | `mov edx, READ_WRITE`                                     | It puts the number `READ_WRITE` (that is 3) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 52       | `mov ecx, PRIVATE`                                        | It puts the number `PRIVATE` (that is 0x22) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 53       | `mov r8d, -1`                                             | It puts the number -1 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 54       | `xor r9d, r9d`                                            | It compares `r9d` with itself, bit by bit. Equal bits give 0, so `r9d` becomes 0. This is the short way to write 0 into a register. Writing to `r9d` sets the upper half of `r9` to 0. ZF becomes 1. |
| 55       | `call mmap wrt ..plt`                                     | It calls the function `mmap`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `mmap`. When `mmap` is done, its `ret` comes back to the next line. What `mmap` does: gives pages of memory. The words `wrt ..plt` let the linker find it in a library. |
| 56       | `.Get_Pages_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Get_Pages_Pop_Registers`. |
| 57       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 58       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 69       | `Free_Pages:`                                             | The function `Free_Pages` begins here. What it does: Gives pages back to the system. |
| 70       | `.Free_Pages_Push_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Free_Pages_Push_Registers`. |
| 71       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 72       | `call munmap wrt ..plt`                                   | It calls the function `munmap`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `munmap`. When `munmap` is done, its `ret` comes back to the next line. What `munmap` does: gives pages back. The words `wrt ..plt` let the linker find it in a library. |
| 73       | `.Free_Pages_Pop_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Free_Pages_Pop_Registers`. |
| 74       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 75       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 85       | `main:`                                                   | The function `main` begins here. What it does: Uses one page. |
| 86       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 87       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 88       | `mov edi, PAGE`                                           | It puts the number `PAGE` (that is 4096) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 89       | `call Get_Pages`                                          | It calls the function `Get_Pages`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Get_Pages`. When `Get_Pages` is done, its `ret` comes back to the next line. What `Get_Pages` does: Asks the system for memory. |
| 90       | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 91       | `mov dword [rbx], 42`                                     | It copies the number 42 into the memory at the address in `rbx` (4 bytes). The old number there is gone. No flag changes. |
| 92       | `mov dword [rbx+PAGE-4], 99`                              | It copies the number 99 into the memory at the address in `rbx` plus `PAGE` (that is 4096) minus 4 (4 bytes). The old number there is gone. No flag changes. |
| 93       | `mov ecx, ebx`                                            | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 94       | `and ecx, PAGE-1`                                         | It keeps the bits of `ecx` where the number `PAGE-1` also has a 1, and sets all others to 0. Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 95       | `mov esi, [rbx]`                                          | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 96       | `mov edx, [rbx+PAGE-4]`                                   | It goes to the memory at the address in `rbx` plus `PAGE` (that is 4096) minus 4, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 97       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 98       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 99       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 100      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 101      | `mov esi, PAGE`                                           | It puts the number `PAGE` (that is 4096) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 102      | `call Free_Pages`                                         | It calls the function `Free_Pages`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Free_Pages`. When `Free_Pages` is done, its `ret` comes back to the next line. What `Free_Pages` does: Gives pages back to the system. |
| 103      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 104      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 105      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 106      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 112      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `page` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK050
$ nasm -f elf64 page.asm
$ gcc page.o -o page
$ gdb -q ./page
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555193 in main ()
(gdb) x/i $rip
=> 0x555555555193 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 50 page
```

#### Step 1 of 33, line 87: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555193 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555194     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555193` and is now `0x555555555194`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 33, line 88: `mov edi, PAGE`

*load the size of one page*

```text
(gdb) x/i $rip
=> 0x555555555194 <main+1>:    mov    edi,0x1000
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x1000             4096                   r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555199     <main+6>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x1000`. `rip` was `0x555555555194` and is now `0x555555555199`. The instruction is 5 bytes long (`bf 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 33, line 89: `call Get_Pages`

*ask for it*

```text
(gdb) x/i $rip
=> 0x555555555199 <main+6>:    call   0x555555555160 <Get_Pages.Get_Pages_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1000             4096                   r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555160     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555519e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555193    0x00007fffffffea30
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555519e`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Get_Pages`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555199` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `9e 51 55 55 55 55 00 00`. As a number that is `0x55555555519e`.

#### Step 4 of 33, line 48: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555160 <Get_Pages.Get_Pages_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1000             4096                   r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555164     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555519e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555160` and is now `0x555555555164`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 33, line 49: `mov esi, edi`

*place 2: how many bytes*

```text
(gdb) x/i $rip
=> 0x555555555164 <Get_Pages.Get_Pages_Push_Registers+4>:    mov    esi,edi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x1000             4096                   r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555166     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555519e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `esi`. The number is 4096 (in hex `0x1000`). Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `edi` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x1000`. `rip` was `0x555555555164` and is now `0x555555555166`. The instruction is 2 bytes long (`89 fe`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 33, line 50: `xor edi, edi`

*place 1: any address is good*

```text
(gdb) x/i $rip
=> 0x555555555166 <Get_Pages.Get_Pages_Push_Registers+6>:    xor    edi,edi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555168     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555519e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edi`. Before, it held 4096 (in hex `0x1000`).
- **Registers:**  `rdi` was `0x1000` and is now `0x0`. `rip` was `0x555555555166` and is now `0x555555555168`. The instruction is 2 bytes long (`31 ff`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 33, line 51: `mov edx, READ_WRITE`

*place 3: what is allowed*

```text
(gdb) x/i $rip
=> 0x555555555168 <Get_Pages.Get_Pages_Push_Registers+8>:    mov    edx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
* rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516d     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555519e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It puts the number `3` into `edx`. That fills 4 bytes. Before, `edx` held `0xffffeb08` (with a sign that is -5368). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x3`. `rip` was `0x555555555168` and is now `0x55555555516d`. The instruction is 5 bytes long (`ba 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 33, line 52: `mov ecx, PRIVATE`

*place 4: what kind of memory*

```text
(gdb) x/i $rip
=> 0x55555555516d <Get_Pages.Get_Pages_Push_Registers+13>:    mov    ecx,0x22
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x22               34                     r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555172     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555519e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It puts the number 34 (in hex `0x22`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x55557db0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557db0` and is now `0x22`. `rip` was `0x55555555516d` and is now `0x555555555172`. The instruction is 5 bytes long (`b9 22 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 33, line 53: `mov r8d, -1`

*place 5: no file*

```text
(gdb) x/i $rip
=> 0x555555555172 <Get_Pages.Get_Pages_Push_Registers+18>:    mov    r8d,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x22               34                     r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555178     <Get_Pages.Get_Page…   gs_base 0x0                0
* r8  0xffffffff         4294967295             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555519e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xf7e12680`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffff7e12680` and is now `0xffffffff`. `rip` was `0x555555555172` and is now `0x555555555178`. The instruction is 6 bytes long (`41 b8 ff ff ff ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 33, line 54: `xor r9d, r9d`

*place 6: begin at 0*

```text
(gdb) x/i $rip
=> 0x555555555178 <Get_Pages.Get_Pages_Push_Registers+24>:    xor    r9d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408      * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x22               34                     r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517b     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555519e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r9d`. Before, it held `0xf7e13fa0` (with a sign that is -136233056).
- **Registers:**  `r9` was `0x7ffff7e13fa0` and is now `0x0`. `rip` was `0x555555555178` and is now `0x55555555517b`. The instruction is 3 bytes long (`45 31 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 33, line 55: `call mmap wrt ..plt`

*ask Linux*

```text
(gdb) x/i $rip
=> 0x55555555517b <Get_Pages.Get_Pages_Push_Registers+27>:    call   0x555555555030 <mmap@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555180
(gdb) continue
(gdb) info registers
* rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x22               34                     ss     0x2b               43
* rcx 0x7ffff7d3312c     140737351201068      * r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555180     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555519e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `mmap wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0x7ffff7fb5000`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x7ffff7fb5000`. `rcx` was `0x22` and is now `0x7ffff7d3312c`. `r10` was `0x0` and is now `0x22`. `r11` was `0x203` and is now `0x246`. `rip` was `0x55555555517b` and is now `0x555555555180`. The instruction is 5 bytes long (`e8 b0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 33, line 57: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555180 <Get_Pages.Get_Pages_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555184     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555519e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555193    0x00007fffffffea30
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555180` and is now `0x555555555184`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 13 of 33, line 58: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555184 <Get_Pages.Get_Pages_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555519e     <main+11>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555519e`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555184` and is now `0x55555555519e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `9e 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 14 of 33, line 90: `mov rbx, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x55555555519e <main+11>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
* rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551a1     <main+14>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x7ffff7fb5000`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x7ffff7fb5000`. `rip` was `0x55555555519e` and is now `0x5555555551a1`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 33, line 91: `mov dword [rbx], 42`

*use the first four bytes*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <main+14>:    mov    DWORD PTR [rbx],0x2a
(gdb) x/4xb 0x7ffff7fb5000
0x7ffff7fb5000:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551a7     <main+20>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x7ffff7fb5000
0x7ffff7fb5000:    0x2a    0x00    0x00    0x00
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ffff7fb5000`. That is the address: `0x7ffff7fb5000`. It puts the number 42 (in hex `0x2a`) into the memory at `[rbx]`. That fills 4 bytes. Before, the memory at `[rbx]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x5555555551a1` and is now `0x5555555551a7`. The instruction is 6 bytes long (`c7 03 2a 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ffff7fb5000` were `00 00 00 00` and are now `2a 00 00 00`. The lowest byte stands first. As a number that is 42 (in hex `0x2a`).

#### Step 16 of 33, line 92: `mov dword [rbx+PAGE-4], 99`

*use the last four bytes*

```text
(gdb) x/i $rip
=> 0x5555555551a7 <main+20>:    mov    DWORD PTR [rbx+0xffc],0x63
(gdb) x/4xb 0x7ffff7fb5ffc
0x7ffff7fb5ffc:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551b1     <main+30>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x7ffff7fb5ffc
0x7ffff7fb5ffc:    0x63    0x00    0x00    0x00
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ffff7fb5000`. It calculates `rbx+0xffc` and gets `0x7ffff7fb5ffc`. It puts the number 99 (in hex `0x63`) into the memory at `[rbx+PAGE-4]`. That fills 4 bytes. Before, the memory at `[rbx+PAGE-4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x5555555551a7` and is now `0x5555555551b1`. The instruction is 10 bytes long (`c7 83 fc 0f 00 00 63 00 00 00`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ffff7fb5ffc` were `00 00 00 00` and are now `63 00 00 00`. The lowest byte stands first. As a number that is 99 (in hex `0x63`).

#### Step 17 of 33, line 93: `mov ecx, ebx`

*load the lower half of it*

```text
(gdb) x/i $rip
=> 0x5555555551b1 <main+30>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
* rcx 0xf7fb5000         4160442368             r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551b3     <main+32>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `0xf7fb5000` (with a sign that is -134524928). Before, `ecx` held `0xf7d3312c`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ffff7d3312c` and is now `0xf7fb5000`. `rip` was `0x5555555551b1` and is now `0x5555555551b3`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 33, line 94: `and ecx, PAGE-1`

*keep the lowest 12 bits*

```text
(gdb) x/i $rip
=> 0x5555555551b3 <main+32>:    and    ecx,0xfff
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
* rcx 0x0                0                      r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551b9     <main+38>           gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `1111 0111 1111 1011 0101 0000 0000 0000 first0000 0000 0000 0000 0000 1111 1111 1111 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rcx` was `0xf7fb5000` and is now `0x0`. `rip` was `0x5555555551b3` and is now `0x5555555551b9`. The instruction is 6 bytes long (`81 e1 ff 0f 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 33, line 95: `mov esi, [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <main+38>:    mov    esi,DWORD PTR [rbx]
(gdb) x/4xb 0x7ffff7fb5000
0x7ffff7fb5000:    0x2a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x0                0                      r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551bb     <main+40>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x7ffff7fb5000
0x7ffff7fb5000:    0x2a    0x00    0x00    0x00
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ffff7fb5000`. That is the address: `0x7ffff7fb5000`. It copies 4 bytes from the memory at `[rbx]` into `esi`. The number is 42 (in hex `0x2a`). Before, `esi` held 4096 (in hex `0x1000`). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1000` and is now `0x2a`. `rip` was `0x5555555551b9` and is now `0x5555555551bb`. The instruction is 2 bytes long (`8b 33`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ffff7fb5000`: `2a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 42 (in hex `0x2a`).

#### Step 20 of 33, line 96: `mov edx, [rbx+PAGE-4]`

*load the last number*

```text
(gdb) x/i $rip
=> 0x5555555551bb <main+40>:    mov    edx,DWORD PTR [rbx+0xffc]
(gdb) x/4xb 0x7ffff7fb5ffc
0x7ffff7fb5ffc:    0x63    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x0                0                      r11 0x246              582                    ds     0x0                0
* rdx 0x63               99                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551c1     <main+46>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x7ffff7fb5ffc
0x7ffff7fb5ffc:    0x63    0x00    0x00    0x00
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ffff7fb5000`. It calculates `rbx+0xffc` and gets `0x7ffff7fb5ffc`. It copies 4 bytes from the memory at `[rbx+PAGE-4]` into `edx`. The number is 99 (in hex `0x63`). Before, `edx` held `3`. That old number is gone now. The memory at `[rbx+PAGE-4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x3` and is now `0x63`. `rip` was `0x5555555551bb` and is now `0x5555555551c1`. The instruction is 6 bytes long (`8b 93 fc 0f 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ffff7fb5ffc`: `63 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 99 (in hex `0x63`).

#### Step 21 of 33, line 97: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551c1 <main+46>:    lea    rdi,[rip+0x2e48]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x0                0                      r11 0x246              582                    ds     0x0                0
  rdx 0x63               99                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551c8     <main+53>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x0` and is now `0x555555558010`. `rip` was `0x5555555551c1` and is now `0x5555555551c8`. The instruction is 7 bytes long (`48 8d 3d 48 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 33, line 98: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551c8 <main+53>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x0                0                      r11 0x246              582                    ds     0x0                0
  rdx 0x63               99                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551ca     <main+55>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7fb5000` (with a sign that is -134524928).
- **Registers:**  `rax` was `0x7ffff7fb5000` and is now `0x0`. `rip` was `0x5555555551c8` and is now `0x5555555551ca`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 33, line 99: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551ca <main+55>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x29               41                     r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400      * r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551cf     <main+60>           gs_base 0x0                0
* r8  0x29               41                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 41 (in hex `0x29`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x29`. `rdx` was `0x63` and is now `0x0`. `rsi` was `0x2a` and is now `0x7fffffffe810`. `rdi` was `0x555555558010` and is now `0x7fffffffe7e0`. `r8` was `0xffffffff` and is now `0x29`. `r10` was `0x22` and is now `0x1010`. `r11` was `0x246` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551ca` and is now `0x5555555551cf`. The instruction is 5 bytes long (`e8 71 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 33, line 100: `mov rdi, rbx`

*load the address*

```text
(gdb) x/i $rip
=> 0x5555555551cf <main+60>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x29               41                     r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d2     <main+63>           gs_base 0x0                0
  r8  0x29               41                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x7ffff7fb5000`. Before, `rdi` held `0x7fffffffe7e0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x7ffff7fb5000`. `rip` was `0x5555555551cf` and is now `0x5555555551d2`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 33, line 101: `mov esi, PAGE`

*load the size*

```text
(gdb) x/i $rip
=> 0x5555555551d2 <main+63>:    mov    esi,0x1000
(gdb) stepi
(gdb) info registers
  rax 0x29               41                     r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d7     <main+68>           gs_base 0x0                0
  r8  0x29               41                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe810` (with a sign that is -6128). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe810` and is now `0x1000`. `rip` was `0x5555555551d2` and is now `0x5555555551d7`. The instruction is 5 bytes long (`be 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 33, line 102: `call Free_Pages`

*give it back*

```text
(gdb) x/i $rip
=> 0x5555555551d7 <main+68>:    call   0x555555555185 <Free_Pages.Free_Pages_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x29               41                     r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555185     <Free_Pages.Free_Pa…   gs_base 0x0                0
  r8  0x29               41                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551dc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555193    0x00007fffffffea30
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551dc`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Free_Pages`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551d7` and is now `0x555555555185`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `dc 51 55 55 55 55 00 00`. As a number that is `0x5555555551dc`.

#### Step 27 of 33, line 71: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555185 <Free_Pages.Free_Pages_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x29               41                     r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555189     <Free_Pages.Free_Pa…   gs_base 0x0                0
  r8  0x29               41                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007fffffffea70    0x00005555555551dc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555185` and is now `0x555555555189`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 33, line 72: `call munmap wrt ..plt`

*tell Linux*

```text
(gdb) x/i $rip
=> 0x555555555189 <Free_Pages.Free_Pages_Push_Registers+4>:    call   0x555555555050 <munmap@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x55555555518e
(gdb) continue
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x1010             4112                   ss     0x2b               43
* rcx 0x7ffff7d33adb     140737351203547      * r11 0x202              514                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518e     <Free_Pages.Free_Pa…   gs_base 0x0                0
  r8  0x29               41                   * eflags 0x217              [ CF PF AF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007fffffffea70    0x00005555555551dc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `munmap wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x29` and is now `0x0`. `rcx` was `0x0` and is now `0x7ffff7d33adb`. `r11` was `0x7ffff7e12ac0` and is now `0x202`. `rip` was `0x555555555189` and is now `0x55555555518e`. The instruction is 5 bytes long (`e8 c2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 33, line 74: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555518e <Free_Pages.Free_Pages_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7d33adb     140737351203547        r11 0x202              514                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555192     <Free_Pages.Free_Pa…   gs_base 0x0                0
  r8  0x29               41                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551dc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555193    0x00007fffffffea30
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555518e` and is now `0x555555555192`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 30 of 33, line 75: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555192 <Free_Pages.Free_Pages_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7d33adb     140737351203547        r11 0x202              514                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551dc     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x29               41                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551dc`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555192` and is now `0x5555555551dc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `dc 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 31 of 33, line 104: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551dc <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7d33adb     140737351203547        r11 0x202              514                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551de     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x29               41                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x5555555551dc` and is now `0x5555555551de`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 33, line 105: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551de <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7d33adb     140737351203547        r11 0x202              514                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x5555555551df     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x29               41                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555193    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x7ffff7fb5000` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x5555555551de` and is now `0x5555555551df`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 33 of 33, line 106: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551df <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7d33adb     140737351203547        r11 0x202              514                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x29               41                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0xf787a4b043eb5bf2
(gdb) x/43xb 0x555555558010
0x555555558010:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x555555558020:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x555555558028:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x555555558030:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x555555558038:    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x5555555551df` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `readonly.asm`: the source code

```nasm
;
; FILE: readonly.asm
;
; DESCRIPTION:
; Writes into a page that may only be read.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern mmap                                                     ; gives pages of memory
extern mprotect                                                 ; changes what is allowed
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

PAGE                          equ 4096                          ; bytes of one page
READ_ONLY                     equ 1                             ; only reading is allowed
READ_WRITE                    equ 3                             ; reading and writing are allowed
PRIVATE                       equ 0x22                          ; belongs to us, and to no file

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "The number is %d.", 10, 0                          ; line that never appears

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks the system for memory.
;
; @details The memory is empty: every byte is 0.
;
; @param   edi  how many bytes
; @retval  rax  address of the first page
;
Get_Pages:
.Get_Pages_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       esi, edi                                            ; place 2: how many bytes
  xor       edi, edi                                            ; place 1: any address is good
  mov       edx, READ_WRITE                                     ; place 3: what is allowed
  mov       ecx, PRIVATE                                        ; place 4: what kind of memory
  mov       r8d, -1                                             ; place 5: no file
  xor       r9d, r9d                                            ; place 6: begin at 0
  call      mmap wrt ..plt                                      ; ask Linux
.Get_Pages_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Changes what is allowed with one page.
;
; @details From now on the processor checks every access.
;
; @param   rdi  address of the page
; @param   esi  what is allowed
; @retval  None
;
Set_Rights:
.Set_Rights_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edx, esi                                            ; place 3: what is allowed
  mov       esi, PAGE                                           ; place 2: how many bytes
  call      mprotect wrt ..plt                                  ; tell Linux
.Set_Rights_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Crashes on purpose.
;
; @details Reading works, writing does not.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       edi, PAGE                                           ; load the size of one page
  call      Get_Pages                                           ; ask for it
  mov       rbx, rax                                            ; keep the address
  mov       dword [rbx], 7                                      ; this is allowed
  mov       rdi, rbx                                            ; load the address
  mov       esi, READ_ONLY                                      ; only reading from now on
  call      Set_Rights                                          ; change the page
  mov       eax, [rbx]                                          ; reading is allowed
  mov       dword [rbx], 8                                      ; this is not allowed
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [rbx]                                          ; load the number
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
| 14       | `extern mmap`                                             | `mmap` is not in this file. The linker finds it in a library. |
| 15       | `extern mprotect`                                         | `mprotect` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `PAGE equ 4096`                                           | It gives a number a name: `PAGE` means `4096` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 21       | `READ_ONLY equ 1`                                         | It gives a number a name: `READ_ONLY` means `1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `READ_WRITE equ 3`                                        | It gives a number a name: `READ_WRITE` means `3` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 23       | `PRIVATE equ 0x22`                                        | It gives a number a name: `PRIVATE` means `0x22` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 30       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 31       | `db "The number is %d.", 10, 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `Get_Pages:`                                              | The function `Get_Pages` begins here. What it does: Asks the system for memory. |
| 48       | `.Get_Pages_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Get_Pages_Push_Registers`. |
| 49       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 50       | `mov esi, edi`                                            | It copies the number in `edi` into `esi`. `edi` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 51       | `xor edi, edi`                                            | It compares `edi` with itself, bit by bit. Equal bits give 0, so `edi` becomes 0. This is the short way to write 0 into a register. Writing to `edi` sets the upper half of `rdi` to 0. ZF becomes 1. |
| 52       | `mov edx, READ_WRITE`                                     | It puts the number `READ_WRITE` (that is 3) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 53       | `mov ecx, PRIVATE`                                        | It puts the number `PRIVATE` (that is 0x22) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 54       | `mov r8d, -1`                                             | It puts the number -1 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 55       | `xor r9d, r9d`                                            | It compares `r9d` with itself, bit by bit. Equal bits give 0, so `r9d` becomes 0. This is the short way to write 0 into a register. Writing to `r9d` sets the upper half of `r9` to 0. ZF becomes 1. |
| 56       | `call mmap wrt ..plt`                                     | It calls the function `mmap`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `mmap`. When `mmap` is done, its `ret` comes back to the next line. What `mmap` does: gives pages of memory. The words `wrt ..plt` let the linker find it in a library. |
| 57       | `.Get_Pages_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Get_Pages_Pop_Registers`. |
| 58       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 59       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 70       | `Set_Rights:`                                             | The function `Set_Rights` begins here. What it does: Changes what is allowed with one page. |
| 71       | `.Set_Rights_Push_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Set_Rights_Push_Registers`. |
| 72       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 73       | `mov edx, esi`                                            | It copies the number in `esi` into `edx`. `esi` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 74       | `mov esi, PAGE`                                           | It puts the number `PAGE` (that is 4096) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 75       | `call mprotect wrt ..plt`                                 | It calls the function `mprotect`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `mprotect`. When `mprotect` is done, its `ret` comes back to the next line. What `mprotect` does: changes what is allowed. The words `wrt ..plt` let the linker find it in a library. |
| 76       | `.Set_Rights_Pop_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Set_Rights_Pop_Registers`. |
| 77       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 78       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 88       | `main:`                                                   | The function `main` begins here. What it does: Crashes on purpose. |
| 89       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 90       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 91       | `mov edi, PAGE`                                           | It puts the number `PAGE` (that is 4096) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 92       | `call Get_Pages`                                          | It calls the function `Get_Pages`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Get_Pages`. When `Get_Pages` is done, its `ret` comes back to the next line. What `Get_Pages` does: Asks the system for memory. |
| 93       | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 94       | `mov dword [rbx], 7`                                      | It copies the number 7 into the memory at the address in `rbx` (4 bytes). The old number there is gone. No flag changes. |
| 95       | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 96       | `mov esi, READ_ONLY`                                      | It puts the number `READ_ONLY` (that is 1) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 97       | `call Set_Rights`                                         | It calls the function `Set_Rights`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_Rights`. When `Set_Rights` is done, its `ret` comes back to the next line. What `Set_Rights` does: Changes what is allowed with one page. |
| 98       | `mov eax, [rbx]`                                          | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 99       | `mov dword [rbx], 8`                                      | It copies the number 8 into the memory at the address in `rbx` (4 bytes). The old number there is gone. No flag changes. |
| 100      | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 101      | `mov esi, [rbx]`                                          | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 102      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 103      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 104      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 105      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 106      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 107      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 113      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `readonly` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK050
$ nasm -f elf64 readonly.asm
$ gcc readonly.o -o readonly
$ gdb -q ./readonly
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555519a in main ()
(gdb) x/i $rip
=> 0x55555555519a <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 50 readonly
```

#### Step 1 of 26, line 90: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555519a <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea08     140737488349704        r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x7fffffffe9f8     140737488349688        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8c0     0x7fffffffe8c0       * rip    0x55555555519b     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe8f0:    0x00007fffffffe930    0x00007ffff7fe2d46
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe8c8` becomes `0x7fffffffe8c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe8c8` and is now `0x7fffffffe8c0`. `rip` was `0x55555555519a` and is now `0x55555555519b`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe8c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 26, line 91: `mov edi, PAGE`

*load the size of one page*

```text
(gdb) x/i $rip
=> 0x55555555519b <main+1>:    mov    edi,0x1000
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea08     140737488349704        r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x7fffffffe9f8     140737488349688        r13 0x1                1                      fs     0x0                0
* rdi 0x1000             4096                   r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8c0     0x7fffffffe8c0       * rip    0x5555555551a0     <main+6>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe8f0:    0x00007fffffffe930    0x00007ffff7fe2d46
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x1000`. `rip` was `0x55555555519b` and is now `0x5555555551a0`. The instruction is 5 bytes long (`bf 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 26, line 92: `call Get_Pages`

*ask for it*

```text
(gdb) x/i $rip
=> 0x5555555551a0 <main+6>:    call   0x555555555160 <Get_Pages.Get_Pages_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea08     140737488349704        r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x7fffffffe9f8     140737488349688        r13 0x1                1                      fs     0x0                0
  rdi 0x1000             4096                   r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8b8     0x7fffffffe8b8       * rip    0x555555555160     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b8:    0x00005555555551a5    0x0000000000000000
0x7fffffffe8c8:    0x00007ffff7c2a601    0x00007fffffffe9b0
0x7fffffffe8d8:    0x00007fffffffe9f8    0x00000001f7fc0000
0x7fffffffe8e8:    0x000055555555519a    0x00007fffffffe930
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551a5`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Get_Pages`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe8c0` and is now `0x7fffffffe8b8`. `rip` was `0x5555555551a0` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe8b8`, holds `a5 51 55 55 55 55 00 00`. As a number that is `0x5555555551a5`.

#### Step 4 of 26, line 49: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555160 <Get_Pages.Get_Pages_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea08     140737488349704        r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x7fffffffe9f8     140737488349688        r13 0x1                1                      fs     0x0                0
  rdi 0x1000             4096                   r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x555555555164     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000000    0x00005555555551a5
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe8b8`. The processor calculates 0x7fffffffe8b8 − 8 = 0x7fffffffe8b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe8b8` and is now `0x7fffffffe8b0`. `rip` was `0x555555555160` and is now `0x555555555164`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 26, line 50: `mov esi, edi`

*place 2: how many bytes*

```text
(gdb) x/i $rip
=> 0x555555555164 <Get_Pages.Get_Pages_Push_Registers+4>:    mov    esi,edi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea08     140737488349704        r12 0x7fffffffe9f8     140737488349688        es     0x0                0
* rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x1000             4096                   r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x555555555166     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000000    0x00005555555551a5
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `esi`. The number is 4096 (in hex `0x1000`). Before, `esi` held `0xffffe9f8` (with a sign that is -5640). That old number is gone now. `edi` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe9f8` and is now `0x1000`. `rip` was `0x555555555164` and is now `0x555555555166`. The instruction is 2 bytes long (`89 fe`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 26, line 51: `xor edi, edi`

*place 1: any address is good*

```text
(gdb) x/i $rip
=> 0x555555555166 <Get_Pages.Get_Pages_Push_Registers+6>:    xor    edi,edi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea08     140737488349704        r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x555555555168     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000000    0x00005555555551a5
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edi`. Before, it held 4096 (in hex `0x1000`).
- **Registers:**  `rdi` was `0x1000` and is now `0x0`. `rip` was `0x555555555166` and is now `0x555555555168`. The instruction is 2 bytes long (`31 ff`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 26, line 52: `mov edx, READ_WRITE`

*place 3: what is allowed*

```text
(gdb) x/i $rip
=> 0x555555555168 <Get_Pages.Get_Pages_Push_Registers+8>:    mov    edx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
* rdx 0x3                3                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x55555555516d     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000000    0x00005555555551a5
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It puts the number `3` into `edx`. That fills 4 bytes. Before, `edx` held `0xffffea08` (with a sign that is -5624). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffea08` and is now `0x3`. `rip` was `0x555555555168` and is now `0x55555555516d`. The instruction is 5 bytes long (`ba 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 26, line 53: `mov ecx, PRIVATE`

*place 4: what kind of memory*

```text
(gdb) x/i $rip
=> 0x55555555516d <Get_Pages.Get_Pages_Push_Registers+13>:    mov    ecx,0x22
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x22               34                     r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x555555555172     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000000    0x00005555555551a5
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It puts the number 34 (in hex `0x22`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x55557db0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557db0` and is now `0x22`. `rip` was `0x55555555516d` and is now `0x555555555172`. The instruction is 5 bytes long (`b9 22 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 26, line 54: `mov r8d, -1`

*place 5: no file*

```text
(gdb) x/i $rip
=> 0x555555555172 <Get_Pages.Get_Pages_Push_Registers+18>:    mov    r8d,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x22               34                     r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x555555555178     <Get_Pages.Get_Page…   gs_base 0x0                0
* r8  0xffffffff         4294967295             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000000    0x00005555555551a5
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xf7e12680`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffff7e12680` and is now `0xffffffff`. `rip` was `0x555555555172` and is now `0x555555555178`. The instruction is 6 bytes long (`41 b8 ff ff ff ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 26, line 55: `xor r9d, r9d`

*place 6: begin at 0*

```text
(gdb) x/i $rip
=> 0x555555555178 <Get_Pages.Get_Pages_Push_Registers+24>:    xor    r9d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408      * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x22               34                     r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x55555555517b     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000000    0x00005555555551a5
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r9d`. Before, it held `0xf7e13fa0` (with a sign that is -136233056).
- **Registers:**  `r9` was `0x7ffff7e13fa0` and is now `0x0`. `rip` was `0x555555555178` and is now `0x55555555517b`. The instruction is 3 bytes long (`45 31 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 26, line 56: `call mmap wrt ..plt`

*ask Linux*

```text
(gdb) x/i $rip
=> 0x55555555517b <Get_Pages.Get_Pages_Push_Registers+27>:    call   0x555555555030 <mmap@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555180
(gdb) continue
(gdb) info registers
* rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x22               34                     ss     0x2b               43
* rcx 0x7ffff7d3312c     140737351201068      * r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x555555555180     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000000    0x00005555555551a5
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It calls a function that we did not write: `mmap wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0x7ffff7fb5000`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x7ffff7fb5000`. `rcx` was `0x22` and is now `0x7ffff7d3312c`. `r10` was `0x0` and is now `0x22`. `r11` was `0x203` and is now `0x246`. `rip` was `0x55555555517b` and is now `0x555555555180`. The instruction is 5 bytes long (`e8 b0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 26, line 58: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555180 <Get_Pages.Get_Pages_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8b8     0x7fffffffe8b8       * rip    0x555555555184     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b8:    0x00005555555551a5    0x0000000000000000
0x7fffffffe8c8:    0x00007ffff7c2a601    0x00007fffffffe9b0
0x7fffffffe8d8:    0x00007fffffffe9f8    0x00000001f7fc0000
0x7fffffffe8e8:    0x000055555555519a    0x00007fffffffe930
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe8b0`. The processor calculates 0x7fffffffe8b0 + 8 = 0x7fffffffe8b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe8b0` and is now `0x7fffffffe8b8`. `rip` was `0x555555555180` and is now `0x555555555184`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 13 of 26, line 59: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555184 <Get_Pages.Get_Pages_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8c0     0x7fffffffe8c0       * rip    0x5555555551a5     <main+11>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe8f0:    0x00007fffffffe930    0x00007ffff7fe2d46
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551a5`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe8b8` and is now `0x7fffffffe8c0`. `rip` was `0x555555555184` and is now `0x5555555551a5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8b8`. There stood `a5 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 14 of 26, line 93: `mov rbx, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x5555555551a5 <main+11>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
* rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8c0     0x7fffffffe8c0       * rip    0x5555555551a8     <main+14>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe8f0:    0x00007fffffffe930    0x00007ffff7fe2d46
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x7ffff7fb5000`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x7ffff7fb5000`. `rip` was `0x5555555551a5` and is now `0x5555555551a8`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 26, line 94: `mov dword [rbx], 7`

*this is allowed*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <main+14>:    mov    DWORD PTR [rbx],0x7
(gdb) x/4xb 0x7ffff7fb5000
0x7ffff7fb5000:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8c0     0x7fffffffe8c0       * rip    0x5555555551ae     <main+20>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe8f0:    0x00007fffffffe930    0x00007ffff7fe2d46
(gdb) x/4xb 0x7ffff7fb5000
0x7ffff7fb5000:    0x07    0x00    0x00    0x00
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ffff7fb5000`. That is the address: `0x7ffff7fb5000`. It puts the number `7` into the memory at `[rbx]`. That fills 4 bytes. Before, the memory at `[rbx]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x5555555551a8` and is now `0x5555555551ae`. The instruction is 6 bytes long (`c7 03 07 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ffff7fb5000` were `00 00 00 00` and are now `07 00 00 00`. The lowest byte stands first. As a number that is `7`.

#### Step 16 of 26, line 95: `mov rdi, rbx`

*load the address*

```text
(gdb) x/i $rip
=> 0x5555555551ae <main+20>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8c0     0x7fffffffe8c0       * rip    0x5555555551b1     <main+23>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe8f0:    0x00007fffffffe930    0x00007ffff7fe2d46
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x7ffff7fb5000`. Before, `rdi` held `0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x0` and is now `0x7ffff7fb5000`. `rip` was `0x5555555551ae` and is now `0x5555555551b1`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 26, line 96: `mov esi, READ_ONLY`

*only reading from now on*

```text
(gdb) x/i $rip
=> 0x5555555551b1 <main+23>:    mov    esi,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8c0     0x7fffffffe8c0       * rip    0x5555555551b6     <main+28>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe8f0:    0x00007fffffffe930    0x00007ffff7fe2d46
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It puts the number `1` into `esi`. That fills 4 bytes. Before, `esi` held 4096 (in hex `0x1000`). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1000` and is now `0x1`. `rip` was `0x5555555551b1` and is now `0x5555555551b6`. The instruction is 5 bytes long (`be 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 26, line 97: `call Set_Rights`

*change the page*

```text
(gdb) x/i $rip
=> 0x5555555551b6 <main+28>:    call   0x555555555185 <Set_Rights.Set_Rights_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8b8     0x7fffffffe8b8       * rip    0x555555555185     <Set_Rights.Set_Rig…   gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b8:    0x00005555555551bb    0x0000000000000000
0x7fffffffe8c8:    0x00007ffff7c2a601    0x00007fffffffe9b0
0x7fffffffe8d8:    0x00007fffffffe9f8    0x00000001f7fc0000
0x7fffffffe8e8:    0x000055555555519a    0x00007fffffffe930
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551bb`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Set_Rights`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe8c0` and is now `0x7fffffffe8b8`. `rip` was `0x5555555551b6` and is now `0x555555555185`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe8b8`, holds `bb 51 55 55 55 55 00 00`. As a number that is `0x5555555551bb`.

#### Step 19 of 26, line 72: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555185 <Set_Rights.Set_Rights_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x555555555189     <Set_Rights.Set_Rig…   gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000000    0x00005555555551bb
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe8b8`. The processor calculates 0x7fffffffe8b8 − 8 = 0x7fffffffe8b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe8b8` and is now `0x7fffffffe8b0`. `rip` was `0x555555555185` and is now `0x555555555189`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 20 of 26, line 73: `mov edx, esi`

*place 3: what is allowed*

```text
(gdb) x/i $rip
=> 0x555555555189 <Set_Rights.Set_Rights_Push_Registers+4>:    mov    edx,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x55555555518b     <Set_Rights.Set_Rig…   gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000000    0x00005555555551bb
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `edx`. The number is `1`. Before, `edx` held `3`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x3` and is now `0x1`. `rip` was `0x555555555189` and is now `0x55555555518b`. The instruction is 2 bytes long (`89 f2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 26, line 74: `mov esi, PAGE`

*place 2: how many bytes*

```text
(gdb) x/i $rip
=> 0x55555555518b <Set_Rights.Set_Rights_Push_Registers+6>:    mov    esi,0x1000
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
* rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x555555555190     <Set_Rights.Set_Rig…   gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000000    0x00005555555551bb
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `esi`. That fills 4 bytes. Before, `esi` held `1`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0x1000`. `rip` was `0x55555555518b` and is now `0x555555555190`. The instruction is 5 bytes long (`be 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 26, line 75: `call mprotect wrt ..plt`

*tell Linux*

```text
(gdb) x/i $rip
=> 0x555555555190 <Set_Rights.Set_Rights_Push_Registers+11>:    call   0x555555555050 <mprotect@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555555195
(gdb) continue
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
* rcx 0x7ffff7d33a2b     140737351203371      * r11 0x202              514                    ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x555555555195     <Set_Rights.Set_Rig…   gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x217              [ CF PF AF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000000    0x00005555555551bb
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It calls a function that we did not write: `mprotect wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7fb5000` and is now `0x0`. `rcx` was `0x7ffff7d3312c` and is now `0x7ffff7d33a2b`. `r11` was `0x246` and is now `0x202`. `rip` was `0x555555555190` and is now `0x555555555195`. The instruction is 5 bytes long (`e8 bb fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 26, line 77: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555195 <Set_Rights.Set_Rights_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d33a2b     140737351203371        r11 0x202              514                    ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8b8     0x7fffffffe8b8       * rip    0x555555555199     <Set_Rights.Set_Rig…   gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b8:    0x00005555555551bb    0x0000000000000000
0x7fffffffe8c8:    0x00007ffff7c2a601    0x00007fffffffe9b0
0x7fffffffe8d8:    0x00007fffffffe9f8    0x00000001f7fc0000
0x7fffffffe8e8:    0x000055555555519a    0x00007fffffffe930
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe8b0`. The processor calculates 0x7fffffffe8b0 + 8 = 0x7fffffffe8b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe8b0` and is now `0x7fffffffe8b8`. `rip` was `0x555555555195` and is now `0x555555555199`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 24 of 26, line 78: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555199 <Set_Rights.Set_Rights_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d33a2b     140737351203371        r11 0x202              514                    ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8c0     0x7fffffffe8c0       * rip    0x5555555551bb     <main+33>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe8f0:    0x00007fffffffe930    0x00007ffff7fe2d46
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551bb`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe8b8` and is now `0x7fffffffe8c0`. `rip` was `0x555555555199` and is now `0x5555555551bb`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8b8`. There stood `bb 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 25 of 26, line 98: `mov eax, [rbx]`

*reading is allowed*

```text
(gdb) x/i $rip
=> 0x5555555551bb <main+33>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x7ffff7fb5000
0x7ffff7fb5000:    0x07    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d33a2b     140737351203371        r11 0x202              514                    ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8c0     0x7fffffffe8c0       * rip    0x5555555551bd     <main+35>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe8f0:    0x00007fffffffe930    0x00007ffff7fe2d46
(gdb) x/4xb 0x7ffff7fb5000
0x7ffff7fb5000:    0x07    0x00    0x00    0x00
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ffff7fb5000`. That is the address: `0x7ffff7fb5000`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `7`. Before, `eax` held `0`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x7`. `rip` was `0x5555555551bb` and is now `0x5555555551bd`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ffff7fb5000`: `07 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `7`.

#### Step 26 of 26, line 99: `mov dword [rbx], 8`

*this is not allowed*

```text
(gdb) x/i $rip
=> 0x5555555551bd <main+35>:    mov    DWORD PTR [rbx],0x8
(gdb) x/4xb 0x7ffff7fb5000
0x7ffff7fb5000:    0x07    0x00    0x00    0x00
(gdb) stepi
(gdb) info program
Last stopped for thread 1 (Thread 0x7ffff7fa3740 (LWP 88604)).
    Using the running image of child process 88604.
Program stopped at 0x5555555551bd.
It stopped with signal SIGSEGV, Segmentation fault.
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d33a2b     140737351203371        r11 0x202              514                    ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9f8     140737488349688        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe970     0x7fffffffe970         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8c0     0x7fffffffe8c0         rip    0x5555555551bd     <main+35>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8d0:    0x00007fffffffe9b0    0x00007fffffffe9f8
0x7fffffffe8e0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe8f0:    0x00007fffffffe930    0x00007ffff7fe2d46
(gdb) x/4xb 0x7ffff7fb5000
0x7ffff7fb5000:    0x07    0x00    0x00    0x00
(gdb) x/19xb 0x555555558010
0x555555558010:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x555555558020:    0x2e    0x0a    0x00
```

- **What:** The instruction wants the memory at `0x7ffff7fb5000`. **The program crashes here.** The processor cannot do this step. The program has touched memory in a way that is not allowed. Linux sends it the signal `SIGSEGV`, a segmentation fault. The registers keep their numbers, and `rip` still points to this instruction. Compare this step with the text of the lesson: the mistake is on purpose.
- **Registers:**  `rip` is still `0x5555555551bd`. It still points to the same instruction. All other registers keep their numbers.
- **Flags:** No flag changes, because the step was not done. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step was not done. No byte in memory has changed.

This was the last step.

**7 lines did not run.** The program crashes before it comes there. You find the words for each line above:

`100` `lea rdi, [Text]`<br>`101` `mov esi, [rbx]`<br>`102` `xor eax, eax`<br>`103` `call printf wrt ..plt`<br>`105` `xor eax, eax`<br>`106` `pop rbx`<br>`107` `ret`

---

## `code42.asm`: the source code

```nasm
;
; FILE: code42.asm
;
; DESCRIPTION:
; Writes a function byte by byte, and runs it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern mmap                                                     ; gives pages of memory
extern mprotect                                                 ; changes what is allowed
extern munmap                                                   ; gives pages back
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

PAGE                          equ 4096                          ; bytes of one page
READ_WRITE                    equ 3                             ; reading and writing are allowed
READ_EXECUTE                  equ 5                             ; reading and running are allowed
PRIVATE                       equ 0x22                          ; belongs to us, and to no file

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Machine_Code:
  db        0xB8, 42, 0, 0, 0                                   ; mov eax, 42
  db        0xC3                                                ; ret
Text:
  db        "the new function says %d", 10, 0                   ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks the system for memory.
;
; @details The memory is empty: every byte is 0.
;
; @param   edi  how many bytes
; @retval  rax  address of the first page
;
Get_Pages:
.Get_Pages_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       esi, edi                                            ; place 2: how many bytes
  xor       edi, edi                                            ; place 1: any address is good
  mov       edx, READ_WRITE                                     ; place 3: what is allowed
  mov       ecx, PRIVATE                                        ; place 4: what kind of memory
  mov       r8d, -1                                             ; place 5: no file
  xor       r9d, r9d                                            ; place 6: begin at 0
  call      mmap wrt ..plt                                      ; ask Linux
.Get_Pages_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Changes what is allowed with one page.
;
; @details From now on the processor checks every access.
;
; @param   rdi  address of the page
; @param   esi  what is allowed
; @retval  None
;
Set_Rights:
.Set_Rights_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edx, esi                                            ; place 3: what is allowed
  mov       esi, PAGE                                           ; place 2: how many bytes
  call      mprotect wrt ..plt                                  ; tell Linux
.Set_Rights_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Gives pages back to the system.
;
; @details After that the addresses belong to nobody.
;
; @param   rdi  address of the first page
; @param   esi  how many bytes
; @retval  None
;
Free_Pages:
.Free_Pages_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  call      munmap wrt ..plt                                    ; tell Linux
.Free_Pages_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Copies six bytes into a page and calls them.
;
; @details First the page can be written, then it can be run. Never both.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       edi, PAGE                                           ; load the size of one page
  call      Get_Pages                                           ; ask for it
  mov       rbx, rax                                            ; keep the address
  mov       eax, [Machine_Code]                                 ; load the first four bytes
  mov       [rbx], eax                                          ; copy them
  mov       ax, [Machine_Code+4]                                ; load the last two bytes
  mov       [rbx+4], ax                                         ; copy them
  mov       rdi, rbx                                            ; load the address
  mov       esi, READ_EXECUTE                                   ; it may run now
  call      Set_Rights                                          ; change the page
  call      rbx                                                 ; run the bytes
  mov       esi, eax                                            ; load the answer
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  mov       rdi, rbx                                            ; load the address
  mov       esi, PAGE                                           ; load the size
  call      Free_Pages                                          ; give it back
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
| 14       | `extern mmap`                                             | `mmap` is not in this file. The linker finds it in a library. |
| 15       | `extern mprotect`                                         | `mprotect` is not in this file. The linker finds it in a library. |
| 16       | `extern munmap`                                           | `munmap` is not in this file. The linker finds it in a library. |
| 17       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 19       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `PAGE equ 4096`                                           | It gives a number a name: `PAGE` means `4096` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `READ_WRITE equ 3`                                        | It gives a number a name: `READ_WRITE` means `3` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 23       | `READ_EXECUTE equ 5`                                      | It gives a number a name: `READ_EXECUTE` means `5` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `PRIVATE equ 0x22`                                        | It gives a number a name: `PRIVATE` means `0x22` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 30       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 31       | `Machine_Code:`                                           | A name for the memory that follows. In the code, `Machine_Code` is the address of its first byte, and `[Machine_Code]` is what lies there. |
| 32       | `db 0xB8, 42, 0, 0, 0`                                    | It writes 5 numbers into memory. `db` means 1 byte for each number. |
| 33       | `db 0xC3`                                                 | It writes a number into memory. `db` means 1 byte for each number. |
| 34       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 35       | `db "the new function says %d", 10, 0`                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 41       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 51       | `Get_Pages:`                                              | The function `Get_Pages` begins here. What it does: Asks the system for memory. |
| 52       | `.Get_Pages_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Get_Pages_Push_Registers`. |
| 53       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 54       | `mov esi, edi`                                            | It copies the number in `edi` into `esi`. `edi` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 55       | `xor edi, edi`                                            | It compares `edi` with itself, bit by bit. Equal bits give 0, so `edi` becomes 0. This is the short way to write 0 into a register. Writing to `edi` sets the upper half of `rdi` to 0. ZF becomes 1. |
| 56       | `mov edx, READ_WRITE`                                     | It puts the number `READ_WRITE` (that is 3) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 57       | `mov ecx, PRIVATE`                                        | It puts the number `PRIVATE` (that is 0x22) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 58       | `mov r8d, -1`                                             | It puts the number -1 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 59       | `xor r9d, r9d`                                            | It compares `r9d` with itself, bit by bit. Equal bits give 0, so `r9d` becomes 0. This is the short way to write 0 into a register. Writing to `r9d` sets the upper half of `r9` to 0. ZF becomes 1. |
| 60       | `call mmap wrt ..plt`                                     | It calls the function `mmap`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `mmap`. When `mmap` is done, its `ret` comes back to the next line. What `mmap` does: gives pages of memory. The words `wrt ..plt` let the linker find it in a library. |
| 61       | `.Get_Pages_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Get_Pages_Pop_Registers`. |
| 62       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 63       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 74       | `Set_Rights:`                                             | The function `Set_Rights` begins here. What it does: Changes what is allowed with one page. |
| 75       | `.Set_Rights_Push_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Set_Rights_Push_Registers`. |
| 76       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 77       | `mov edx, esi`                                            | It copies the number in `esi` into `edx`. `esi` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 78       | `mov esi, PAGE`                                           | It puts the number `PAGE` (that is 4096) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 79       | `call mprotect wrt ..plt`                                 | It calls the function `mprotect`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `mprotect`. When `mprotect` is done, its `ret` comes back to the next line. What `mprotect` does: changes what is allowed. The words `wrt ..plt` let the linker find it in a library. |
| 80       | `.Set_Rights_Pop_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Set_Rights_Pop_Registers`. |
| 81       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 82       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 93       | `Free_Pages:`                                             | The function `Free_Pages` begins here. What it does: Gives pages back to the system. |
| 94       | `.Free_Pages_Push_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Free_Pages_Push_Registers`. |
| 95       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 96       | `call munmap wrt ..plt`                                   | It calls the function `munmap`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `munmap`. When `munmap` is done, its `ret` comes back to the next line. What `munmap` does: gives pages back. The words `wrt ..plt` let the linker find it in a library. |
| 97       | `.Free_Pages_Pop_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Free_Pages_Pop_Registers`. |
| 98       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 99       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 109      | `main:`                                                   | The function `main` begins here. What it does: Copies six bytes into a page and calls them. |
| 110      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 111      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 112      | `mov edi, PAGE`                                           | It puts the number `PAGE` (that is 4096) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 113      | `call Get_Pages`                                          | It calls the function `Get_Pages`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Get_Pages`. When `Get_Pages` is done, its `ret` comes back to the next line. What `Get_Pages` does: Asks the system for memory. |
| 114      | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 115      | `mov eax, [Machine_Code]`                                 | It goes to the memory at the place that is called `Machine_Code`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 116      | `mov [rbx], eax`                                          | It copies the number in `eax` into the memory at the address in `rbx` (4 bytes). The old number there is gone. No flag changes. |
| 117      | `mov ax, [Machine_Code+4]`                                | It goes to the memory at the address of `Machine_Code` plus 4, reads 2 bytes and copies them into `ax`. The memory keeps its number. The old number in `ax` is gone. No flag changes. |
| 118      | `mov [rbx+4], ax`                                         | It copies the number in `ax` into the memory at the address in `rbx` plus 4 (2 bytes). The old number there is gone. No flag changes. |
| 119      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 120      | `mov esi, READ_EXECUTE`                                   | It puts the number `READ_EXECUTE` (that is 5) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 121      | `call Set_Rights`                                         | It calls the function `Set_Rights`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_Rights`. When `Set_Rights` is done, its `ret` comes back to the next line. What `Set_Rights` does: Changes what is allowed with one page. |
| 122      | `call rbx`                                                | It calls the function whose address is in `rbx`.             |
| 123      | `mov esi, eax`                                            | It copies the number in `eax` into `esi`. `eax` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 124      | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 125      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 126      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 127      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 128      | `mov esi, PAGE`                                           | It puts the number `PAGE` (that is 4096) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 129      | `call Free_Pages`                                         | It calls the function `Free_Pages`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Free_Pages`. When `Free_Pages` is done, its `ret` comes back to the next line. What `Free_Pages` does: Gives pages back to the system. |
| 130      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 131      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 132      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 133      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 139      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `code42` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK050
$ nasm -f elf64 code42.asm
$ gcc code42.o -o code42
$ gdb -q ./code42
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00005555555551b8 in main ()
(gdb) x/i $rip
=> 0x5555555551b8 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 50 code42
```

#### Step 1 of 42, line 111: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b8 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b9     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x5555555551b8` and is now `0x5555555551b9`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 42, line 112: `mov edi, PAGE`

*load the size of one page*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <main+1>:    mov    edi,0x1000
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x1000             4096                   r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551be     <main+6>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x1000`. `rip` was `0x5555555551b9` and is now `0x5555555551be`. The instruction is 5 bytes long (`bf 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 42, line 113: `call Get_Pages`

*ask for it*

```text
(gdb) x/i $rip
=> 0x5555555551be <main+6>:    call   0x555555555170 <Get_Pages.Get_Pages_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1000             4096                   r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555170     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c3    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b8    0x00007fffffffea20
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551c3`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Get_Pages`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551be` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `c3 51 55 55 55 55 00 00`. As a number that is `0x5555555551c3`.

#### Step 4 of 42, line 53: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555170 <Get_Pages.Get_Pages_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1000             4096                   r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551c3
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555170` and is now `0x555555555174`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 42, line 54: `mov esi, edi`

*place 2: how many bytes*

```text
(gdb) x/i $rip
=> 0x555555555174 <Get_Pages.Get_Pages_Push_Registers+4>:    mov    esi,edi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x1000             4096                   r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555176     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551c3
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `esi`. The number is 4096 (in hex `0x1000`). Before, `esi` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `edi` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x1000`. `rip` was `0x555555555174` and is now `0x555555555176`. The instruction is 2 bytes long (`89 fe`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 42, line 55: `xor edi, edi`

*place 1: any address is good*

```text
(gdb) x/i $rip
=> 0x555555555176 <Get_Pages.Get_Pages_Push_Registers+6>:    xor    edi,edi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555178     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551c3
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edi`. Before, it held 4096 (in hex `0x1000`).
- **Registers:**  `rdi` was `0x1000` and is now `0x0`. `rip` was `0x555555555176` and is now `0x555555555178`. The instruction is 2 bytes long (`31 ff`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 42, line 56: `mov edx, READ_WRITE`

*place 3: what is allowed*

```text
(gdb) x/i $rip
=> 0x555555555178 <Get_Pages.Get_Pages_Push_Registers+8>:    mov    edx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
* rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517d     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551c3
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `3` into `edx`. That fills 4 bytes. Before, `edx` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeaf8` and is now `0x3`. `rip` was `0x555555555178` and is now `0x55555555517d`. The instruction is 5 bytes long (`ba 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 42, line 57: `mov ecx, PRIVATE`

*place 4: what kind of memory*

```text
(gdb) x/i $rip
=> 0x55555555517d <Get_Pages.Get_Pages_Push_Registers+13>:    mov    ecx,0x22
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x22               34                     r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555182     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551c3
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 34 (in hex `0x22`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x55557da8`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557da8` and is now `0x22`. `rip` was `0x55555555517d` and is now `0x555555555182`. The instruction is 5 bytes long (`b9 22 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 42, line 58: `mov r8d, -1`

*place 5: no file*

```text
(gdb) x/i $rip
=> 0x555555555182 <Get_Pages.Get_Pages_Push_Registers+18>:    mov    r8d,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x22               34                     r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555188     <Get_Pages.Get_Page…   gs_base 0x0                0
* r8  0xffffffff         4294967295             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551c3
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xf7e12680`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffff7e12680` and is now `0xffffffff`. `rip` was `0x555555555182` and is now `0x555555555188`. The instruction is 6 bytes long (`41 b8 ff ff ff ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 42, line 59: `xor r9d, r9d`

*place 6: begin at 0*

```text
(gdb) x/i $rip
=> 0x555555555188 <Get_Pages.Get_Pages_Push_Registers+24>:    xor    r9d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408      * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x22               34                     r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518b     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551c3
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r9d`. Before, it held `0xf7e13fa0` (with a sign that is -136233056).
- **Registers:**  `r9` was `0x7ffff7e13fa0` and is now `0x0`. `rip` was `0x555555555188` and is now `0x55555555518b`. The instruction is 3 bytes long (`45 31 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 42, line 60: `call mmap wrt ..plt`

*ask Linux*

```text
(gdb) x/i $rip
=> 0x55555555518b <Get_Pages.Get_Pages_Push_Registers+27>:    call   0x555555555030 <mmap@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555190
(gdb) continue
(gdb) info registers
* rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x22               34                     ss     0x2b               43
* rcx 0x7ffff7d3312c     140737351201068      * r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555190     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551c3
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `mmap wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0x7ffff7fb5000`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x7ffff7fb5000`. `rcx` was `0x22` and is now `0x7ffff7d3312c`. `r10` was `0x0` and is now `0x22`. `r11` was `0x203` and is now `0x246`. `rip` was `0x55555555518b` and is now `0x555555555190`. The instruction is 5 bytes long (`e8 a0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 42, line 62: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555190 <Get_Pages.Get_Pages_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555194     <Get_Pages.Get_Page…   gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c3    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b8    0x00007fffffffea20
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555190` and is now `0x555555555194`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 13 of 42, line 63: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555194 <Get_Pages.Get_Pages_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c3     <main+11>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551c3`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555194` and is now `0x5555555551c3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `c3 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 14 of 42, line 114: `mov rbx, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x5555555551c3 <main+11>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7fb5000     140737353830400        r9  0x0                0                      cs     0x33               51
* rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c6     <main+14>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x7ffff7fb5000`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x7ffff7fb5000`. `rip` was `0x5555555551c3` and is now `0x5555555551c6`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 42, line 115: `mov eax, [Machine_Code]`

*load the first four bytes*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <main+14>:    mov    eax,DWORD PTR [rip+0x2e44]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x2ab8             10936                  r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551cc     <main+20>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Machine_Code`. It copies 4 bytes from the memory at `[Machine_Code]` into `eax`. The number is 10936 (in hex `0x2ab8`). Before, `eax` held `0xf7fb5000`. That old number is gone now. The memory at `[Machine_Code]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7fb5000` and is now `0x2ab8`. `rip` was `0x5555555551c6` and is now `0x5555555551cc`. The instruction is 6 bytes long (`8b 05 44 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Machine_Code`): `b8 2a 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10936 (in hex `0x2ab8`).

#### Step 16 of 42, line 116: `mov [rbx], eax`

*copy them*

```text
(gdb) x/i $rip
=> 0x5555555551cc <main+20>:    mov    DWORD PTR [rbx],eax
(gdb) x/4xb 0x7ffff7fb5000
0x7ffff7fb5000:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2ab8             10936                  r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ce     <main+22>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x7ffff7fb5000
0x7ffff7fb5000:    0xb8    0x2a    0x00    0x00
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ffff7fb5000`. That is the address: `0x7ffff7fb5000`. It copies 4 bytes from `eax` into the memory at `[rbx]`. The number is 10936 (in hex `0x2ab8`). Before, the memory at `[rbx]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551cc` and is now `0x5555555551ce`. The instruction is 2 bytes long (`89 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ffff7fb5000` were `00 00 00 00` and are now `b8 2a 00 00`. The lowest byte stands first. As a number that is 10936 (in hex `0x2ab8`).

#### Step 17 of 42, line 117: `mov ax, [Machine_Code+4]`

*load the last two bytes*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main+22>:    mov    ax,WORD PTR [rip+0x2e3f]        # 0x555555558014
(gdb) x/2xb 0x555555558014
0x555555558014:    0x00    0xc3
(gdb) stepi
(gdb) info registers
* rax 0xc300             49920                  r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551d5     <main+29>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/2xb 0x555555558014
0x555555558014:    0x00    0xc3
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558014`. That is the place that we call `Machine_Code+4`. It copies 2 bytes from the memory at `[Machine_Code+4]` into `ax`. The number is `0xc300` (with a sign that is -15616). Before, `ax` held 10936 (in hex `0x2ab8`). That old number is gone now. The memory at `[Machine_Code+4]` still holds its number, because `mov` only copies. `ax` is only 2 bytes of `rax`. The other bytes of `rax` stay as they were.
- **Registers:**  `rax` was `0x2ab8` and is now `0xc300`. `rip` was `0x5555555551ce` and is now `0x5555555551d5`. The instruction is 7 bytes long (`66 8b 05 3f 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Machine_Code+4`): `00 c3`. The lowest byte stands first. Reading does not change them. As a number that is `0xc300` (with a sign that is -15616).

#### Step 18 of 42, line 118: `mov [rbx+4], ax`

*copy them*

```text
(gdb) x/i $rip
=> 0x5555555551d5 <main+29>:    mov    WORD PTR [rbx+0x4],ax
(gdb) x/2xb 0x7ffff7fb5004
0x7ffff7fb5004:    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                  r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551d9     <main+33>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/2xb 0x7ffff7fb5004
0x7ffff7fb5004:    0x00    0xc3
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ffff7fb5000`. It calculates `rbx+0x4` and gets `0x7ffff7fb5004`. It copies 2 bytes from `ax` into the memory at `[rbx+4]`. The number is `0xc300` (with a sign that is -15616). Before, the memory at `[rbx+4]` held `0`. That old number is gone now. `ax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551d5` and is now `0x5555555551d9`. The instruction is 4 bytes long (`66 89 43 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ffff7fb5004` were `00 00` and are now `00 c3`. The lowest byte stands first. As a number that is `0xc300` (with a sign that is -15616).

#### Step 19 of 42, line 119: `mov rdi, rbx`

*load the address*

```text
(gdb) x/i $rip
=> 0x5555555551d9 <main+33>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                  r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551dc     <main+36>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x7ffff7fb5000`. Before, `rdi` held `0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x0` and is now `0x7ffff7fb5000`. `rip` was `0x5555555551d9` and is now `0x5555555551dc`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 42, line 120: `mov esi, READ_EXECUTE`

*it may run now*

```text
(gdb) x/i $rip
=> 0x5555555551dc <main+36>:    mov    esi,0x5
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                  r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551e1     <main+41>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `5` into `esi`. That fills 4 bytes. Before, `esi` held 4096 (in hex `0x1000`). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1000` and is now `0x5`. `rip` was `0x5555555551dc` and is now `0x5555555551e1`. The instruction is 5 bytes long (`be 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 42, line 121: `call Set_Rights`

*change the page*

```text
(gdb) x/i $rip
=> 0x5555555551e1 <main+41>:    call   0x555555555195 <Set_Rights.Set_Rights_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                  r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555195     <Set_Rights.Set_Rig…   gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551e6    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b8    0x00007fffffffea20
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551e6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Set_Rights`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551e1` and is now `0x555555555195`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `e6 51 55 55 55 55 00 00`. As a number that is `0x5555555551e6`.

#### Step 22 of 42, line 76: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555195 <Set_Rights.Set_Rights_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                  r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555199     <Set_Rights.Set_Rig…   gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551e6
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555195` and is now `0x555555555199`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 23 of 42, line 77: `mov edx, esi`

*place 3: what is allowed*

```text
(gdb) x/i $rip
=> 0x555555555199 <Set_Rights.Set_Rights_Push_Registers+4>:    mov    edx,esi
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                  r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
* rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519b     <Set_Rights.Set_Rig…   gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551e6
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `edx`. The number is `5`. Before, `edx` held `3`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x3` and is now `0x5`. `rip` was `0x555555555199` and is now `0x55555555519b`. The instruction is 2 bytes long (`89 f2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 42, line 78: `mov esi, PAGE`

*place 2: how many bytes*

```text
(gdb) x/i $rip
=> 0x55555555519b <Set_Rights.Set_Rights_Push_Registers+6>:    mov    esi,0x1000
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                  r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d3312c     140737351201068        r11 0x246              582                    ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a0     <Set_Rights.Set_Rig…   gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551e6
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `esi`. That fills 4 bytes. Before, `esi` held `5`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x5` and is now `0x1000`. `rip` was `0x55555555519b` and is now `0x5555555551a0`. The instruction is 5 bytes long (`be 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 42, line 79: `call mprotect wrt ..plt`

*tell Linux*

```text
(gdb) x/i $rip
=> 0x5555555551a0 <Set_Rights.Set_Rights_Push_Registers+11>:    call   0x555555555060 <mprotect@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x5555555551a5
(gdb) continue
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
* rcx 0x7ffff7d33a2b     140737351203371      * r11 0x206              518                    ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a5     <Set_Rights.Set_Rig…   gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x217              [ CF PF AF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551e6
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `mprotect wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc300` and is now `0x0`. `rcx` was `0x7ffff7d3312c` and is now `0x7ffff7d33a2b`. `r11` was `0x246` and is now `0x206`. `rip` was `0x5555555551a0` and is now `0x5555555551a5`. The instruction is 5 bytes long (`e8 bb fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 42, line 81: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a5 <Set_Rights.Set_Rights_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d33a2b     140737351203371        r11 0x206              518                    ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551a9     <Set_Rights.Set_Rig…   gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551e6    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b8    0x00007fffffffea20
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551a5` and is now `0x5555555551a9`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 27 of 42, line 82: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551a9 <Set_Rights.Set_Rights_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d33a2b     140737351203371        r11 0x206              518                    ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551e6     <main+46>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551e6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x5555555551a9` and is now `0x5555555551e6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `e6 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 28 of 42, line 122: `call rbx`

*run the bytes*

```text
(gdb) x/i $rip
=> 0x5555555551e6 <main+46>:    call   rbx
(gdb) nexti
(gdb) info registers
* rax 0x2a               42                     r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d33a2b     140737351203371        r11 0x206              518                    ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1000             4096                   r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551e8     <main+48>           gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `rbx`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 42 (in hex `0x2a`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x2a`. `rip` was `0x5555555551e6` and is now `0x5555555551e8`. The instruction is 2 bytes long (`ff d3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 42, line 123: `mov esi, eax`

*load the answer*

```text
(gdb) x/i $rip
=> 0x5555555551e8 <main+48>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d33a2b     140737351203371        r11 0x206              518                    ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7fb5000     140737353830400        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ea     <main+50>           gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is 42 (in hex `0x2a`). Before, `esi` held 4096 (in hex `0x1000`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1000` and is now `0x2a`. `rip` was `0x5555555551e8` and is now `0x5555555551ea`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 42, line 124: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ea <main+50>:    lea    rdi,[rip+0x2e25]        # 0x555555558016
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d33a2b     140737351203371        r11 0x206              518                    ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558016     93824992247830         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551f1     <main+57>           gs_base 0x0                0
  r8  0xffffffff         4294967295             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558016` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7ffff7fb5000` and is now `0x555555558016`. `rip` was `0x5555555551ea` and is now `0x5555555551f1`. The instruction is 7 bytes long (`48 8d 3d 25 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 42, line 125: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551f1 <main+57>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400        r10 0x22               34                     ss     0x2b               43
  rcx 0x7ffff7d33a2b     140737351203371        r11 0x206              518                    ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558016     93824992247830         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551f3     <main+59>           gs_base 0x0                0
  r8  0xffffffff         4294967295           * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 42 (in hex `0x2a`).
- **Registers:**  `rax` was `0x2a` and is now `0x0`. `rip` was `0x5555555551f1` and is now `0x5555555551f3`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 42, line 126: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551f3 <main+59>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x19               25                     r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7fb5000     140737353830400      * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551f8     <main+64>           gs_base 0x0                0
* r8  0x19               25                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b8
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/32xb 0x555555558010
0x555555558010:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x555555558018:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x555555558020:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x555555558028:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 25 (in hex `0x19`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x19`. `rcx` was `0x7ffff7d33a2b` and is now `0x0`. `rdx` was `0x5` and is now `0x0`. `rsi` was `0x2a` and is now `0x7fffffffe800`. `rdi` was `0x555555558016` and is now `0x7fffffffe7d0`. `r8` was `0xffffffff` and is now `0x19`. `r10` was `0x22` and is now `0x1010`. `r11` was `0x206` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551f3` and is now `0x5555555551f8`. The instruction is 5 bytes long (`e8 48 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 32 of the 42 steps of `code42`.** You find all of them in the extra book [37-pages.pdf](../textbook/steps/37-pages.pdf).

---

## More Programs

The extra book [37-pages.pdf](../textbook/steps/37-pages.pdf) shows the steps of the other programs of this chapter, too: `broken` (24), `canvas` (185), `fixed` (29), `order` (23), `pages` (14), `plusone` (41).

[Back to Week 50](WEEK050.md)
