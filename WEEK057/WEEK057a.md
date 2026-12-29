# Week 57a: Every Line and Every Step in GDB

This is the second notebook of [Week 57](WEEK057.md), *Sorting: Insertion Sort and Counting Steps*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `search.asm`: the source code

```nasm
;
; FILE: search.asm
;
; DESCRIPTION:
; Finds a number in a sorted list.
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
Numbers:
  dd        10, 20, 30, 50, 60, 80                              ; must be sorted
Text:
  db        "%d: index %d", 10, 0                               ; line for one search

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Searches a number in a sorted list.
;
; @details It always asks for the middle. Half of the list falls away.
;
; @param   rdi  address of the list
; @param   esi  the number
; @param   edx  how many
; @retval  eax  index of the number, or -1
;
Search:
.Search_Start:
  xor       r10d, r10d                                          ; lowest index that is possible
  lea       r11d, [rdx-1]                                       ; highest index that is possible
.Search_Look:
  mov       eax, -1                                             ; expect that it is not there
  cmp       r10d, r11d                                          ; is anything left?
  jg        .Search_Done                                        ; no, stop
  lea       eax, [r10+r11]                                      ; add both ends
  shr       eax, 1                                              ; the half is the middle
  cmp       [rdi+rax*4], esi                                    ; compare with the middle
  je        .Search_Done                                        ; found
  jl        .Search_Right                                       ; the middle is too small
  lea       r11d, [rax-1]                                       ; go on in the left half
  jmp       .Search_Look                                        ; look again
.Search_Right:
  lea       r10d, [rax+1]                                       ; go on in the right half
  jmp       .Search_Look                                        ; look again
.Search_Done:
  ret                                                           ; return to caller

;
; @brief   Searches 60 and 40.
;
; @details -1 means that the number is not in the list.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Numbers]                                      ; load address of the list
  mov       esi, 60                                             ; load the number
  mov       edx, 6                                              ; load the count
  call      Search                                              ; search it
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, 60                                             ; load the number
  mov       edx, eax                                            ; load the index
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Numbers]                                      ; load address of the list
  mov       esi, 40                                             ; load the number
  mov       edx, 6                                              ; load the count
  call      Search                                              ; search it
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, 40                                             ; load the number
  mov       edx, eax                                            ; load the index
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
| 23       | `Numbers:`                                                | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 24       | `dd 10, 20, 30, 50, 60, 80`                               | It writes 6 numbers into memory. `dd` means 4 bytes for each number. |
| 25       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "%d: index %d", 10, 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `Search:`                                                 | The function `Search` begins here. What it does: Searches a number in a sorted list. |
| 45       | `.Search_Start:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Search_Start`. |
| 46       | `xor r10d, r10d`                                          | It compares `r10d` with itself, bit by bit. Equal bits give 0, so `r10d` becomes 0. This is the short way to write 0 into a register. Writing to `r10d` sets the upper half of `r10` to 0. ZF becomes 1. |
| 47       | `lea r11d, [rdx-1]`                                       | It works out the address in `rdx` minus 1 and puts this address into `r11d`. It only calculates: it does not read the memory. No flag changes. |
| 48       | `.Search_Look:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Search_Look`. |
| 49       | `mov eax, -1`                                             | It puts the number -1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 50       | `cmp r10d, r11d`                                          | It compares the number in `r10d` (4 bytes) with the number in `r11d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 51       | `jg .Search_Done`                                         | It asks: was the first number greater, with a sign? The flags know it: yes means ZF is 0, and SF and OF are the same. If yes, the program goes on at `.Search_Done`. If no, it simply goes on with the next line. |
| 52       | `lea eax, [r10+r11]`                                      | It works out the address in `r10` plus `r11` and puts this address into `eax`. It only calculates: it does not read the memory. No flag changes. |
| 53       | `shr eax, 1`                                              | It moves all bits of `eax` 1 place to the right. Zeros come in at the left. That is the same as dividing by 2, and the rest is lost. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 54       | `cmp [rdi+rax*4], esi`                                    | It compares the number in memory at the address in `rdi` plus `rax` times 4 (4 bytes) with the number in `esi`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 55       | `je .Search_Done`                                         | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Search_Done`. If no, it simply goes on with the next line. |
| 56       | `jl .Search_Right`                                        | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Search_Right`. If no, it simply goes on with the next line. |
| 57       | `lea r11d, [rax-1]`                                       | It works out the address in `rax` minus 1 and puts this address into `r11d`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `jmp .Search_Look`                                        | It jumps to `.Search_Look`, always, without a question. The program goes on there. No flag changes. |
| 59       | `.Search_Right:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Search_Right`. |
| 60       | `lea r10d, [rax+1]`                                       | It works out the address in `rax` plus 1 and puts this address into `r10d`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `jmp .Search_Look`                                        | It jumps to `.Search_Look`, always, without a question. The program goes on there. No flag changes. |
| 62       | `.Search_Done:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Search_Done`. |
| 63       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 73       | `main:`                                                   | The function `main` begins here. What it does: Searches 60 and 40. |
| 74       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 75       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 76       | `lea rdi, [Numbers]`                                      | It works out the address of `Numbers` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 77       | `mov esi, 60`                                             | It puts the number 60 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 78       | `mov edx, 6`                                              | It puts the number 6 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 79       | `call Search`                                             | It calls the function `Search`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Search`. When `Search` is done, its `ret` comes back to the next line. What `Search` does: Searches a number in a sorted list. |
| 80       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `mov esi, 60`                                             | It puts the number 60 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 82       | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 83       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 84       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 85       | `lea rdi, [Numbers]`                                      | It works out the address of `Numbers` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 86       | `mov esi, 40`                                             | It puts the number 40 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 87       | `mov edx, 6`                                              | It puts the number 6 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 88       | `call Search`                                             | It calls the function `Search`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Search`. When `Search` is done, its `ret` comes back to the next line. What `Search` does: Searches a number in a sorted list. |
| 89       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 90       | `mov esi, 40`                                             | It puts the number 40 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 91       | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 92       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 93       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 94       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 95       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 96       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 97       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 103      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `search` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK057
$ nasm -f elf64 search.asm
$ gcc search.o -o search
$ gdb -q ./search
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555516b in main ()
(gdb) x/i $rip
=> 0x55555555516b <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 57 search
```

#### Step 1 of 78, line 75: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555516b <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516f     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555516b` and is now `0x55555555516f`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 78, line 76: `lea rdi, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x55555555516f <main+4>:    lea    rdi,[rip+0x2e9a]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555176     <main+11>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Numbers`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x55555555516f` and is now `0x555555555176`. The instruction is 7 bytes long (`48 8d 3d 9a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 78, line 77: `mov esi, 60`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555176 <main+11>:    mov    esi,0x3c
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517b     <main+16>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x3c`. `rip` was `0x555555555176` and is now `0x55555555517b`. The instruction is 5 bytes long (`be 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 78, line 78: `mov edx, 6`

*load the count*

```text
(gdb) x/i $rip
=> 0x55555555517b <main+16>:    mov    edx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555180     <main+21>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `6` into `edx`. That fills 4 bytes. Before, `edx` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeaf8` and is now `0x6`. `rip` was `0x55555555517b` and is now `0x555555555180`. The instruction is 5 bytes long (`ba 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 78, line 79: `call Search`

*search it*

```text
(gdb) x/i $rip
=> 0x555555555180 <main+21>:    call   0x555555555140 <Search.Search_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Search.Search_Star…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555185`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Search`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555180` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `85 51 55 55 55 55 00 00`. As a number that is `0x555555555185`.

#### Step 6 of 78, line 46: `xor r10d, r10d`

*lowest index that is possible*

```text
(gdb) x/i $rip
=> 0x555555555140 <Search.Search_Start>:    xor    r10d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555143     <Search.Search_Star…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r10d`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555143`. The instruction is 3 bytes long (`45 31 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 78, line 47: `lea r11d, [rdx-1]`

*highest index that is possible*

```text
(gdb) x/i $rip
=> 0x555555555143 <Search.Search_Start+3>:    lea    r11d,[rdx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232       * r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555147     <Search.Search_Look>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rdx` holds `6`. The result `5` goes into `r11d`.
- **Registers:**  `r11` was `0x203` and is now `0x5`. `rip` was `0x555555555143` and is now `0x555555555147`. The instruction is 4 bytes long (`44 8d 5a ff`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 78, line 49: `mov eax, -1`

*expect that it is not there*

```text
(gdb) x/i $rip
=> 0x555555555147 <Search.Search_Look>:    mov    eax,0xffffffff
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514c     <Search.Search_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0xffffffff`. `rip` was `0x555555555147` and is now `0x55555555514c`. The instruction is 5 bytes long (`b8 ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 78, line 50: `cmp r10d, r11d`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x55555555514c <Search.Search_Look+5>:    cmp    r10d,r11d
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Search.Search_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `0`, with `r11d`, which holds `5`. Secretly it subtracts: 0 − 5 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x55555555514f`. The instruction is 3 bytes long (`45 39 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 78, line 51: `jg .Search_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x55555555514f <Search.Search_Look+8>:    jg     0x55555555516a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555151     <Search.Search_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514f` and is now `0x555555555151`. The instruction is 2 bytes long (`7f 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 78, line 52: `lea eax, [r10+r11]`

*add both ends*

```text
(gdb) x/i $rip
=> 0x555555555151 <Search.Search_Look+10>:    lea    eax,[r10+r11*1]
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Search.Search_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r10` holds `0` and `r11` holds `5`. The result `5` goes into `eax`.
- **Registers:**  `rax` was `0xffffffff` and is now `0x5`. `rip` was `0x555555555151` and is now `0x555555555155`. The instruction is 4 bytes long (`43 8d 04 1a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 78, line 53: `shr eax, 1`

*the half is the middle*

```text
(gdb) x/i $rip
=> 0x555555555155 <Search.Search_Look+14>:    shr    eax,1
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555157     <Search.Search_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `eax` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0101 before = 50000 0000 0000 0000 0000 0000 0000 0010 after = 2`
- **Registers:**  `rax` was `0x5` and is now `0x2`. `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`d1 e8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because the last bit that fell out was 1. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 78, line 54: `cmp [rdi+rax*4], esi`

*compare with the middle*

```text
(gdb) x/i $rip
=> 0x555555555157 <Search.Search_Look+16>:    cmp    DWORD PTR [rdi+rax*4],esi
(gdb) x/4xb 0x555555558018
0x555555558018:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Search.Search_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/4xb 0x555555558018
0x555555558018:    0x1e    0x00    0x00    0x00
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `2`. It calculates `rdi+rax*4` and gets `0x555555558018`. That is the place that we call `Numbers+8`. `cmp` compares the memory at `[rdi+rax*4]`, which holds 30 (in hex `0x1e`), with `esi`, which holds 60 (in hex `0x3c`). Secretly it subtracts: 30 − 60 = -30. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`39 34 87`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Numbers+8`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 14 of 78, line 55: `je .Search_Done`

*found*

```text
(gdb) x/i $rip
=> 0x55555555515a <Search.Search_Look+19>:    je     0x55555555516a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515c     <Search.Search_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x55555555515c`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 78, line 56: `jl .Search_Right`

*the middle is too small*

```text
(gdb) x/i $rip
=> 0x55555555515c <Search.Search_Look+21>:    jl     0x555555555164 <Search.Search_Right>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555164     <Search.Search_Righ…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Search_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555515c` and is now `0x555555555164`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 78, line 60: `lea r10d, [rax+1]`

*go on in the right half*

```text
(gdb) x/i $rip
=> 0x555555555164 <Search.Search_Right>:    lea    r10d,[rax+0x1]
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555168     <Search.Search_Righ…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `2`. The result `3` goes into `r10d`.
- **Registers:**  `r10` was `0x0` and is now `0x3`. `rip` was `0x555555555164` and is now `0x555555555168`. The instruction is 4 bytes long (`44 8d 50 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 78, line 61: `jmp .Search_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x555555555168 <Search.Search_Right+4>:    jmp    0x555555555147 <Search.Search_Look>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555147     <Search.Search_Look>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Search_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555168` and is now `0x555555555147`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 78, line 49: `mov eax, -1`

*expect that it is not there*

```text
(gdb) x/i $rip
=> 0x555555555147 <Search.Search_Look>:    mov    eax,0xffffffff
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514c     <Search.Search_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `eax`. That fills 4 bytes. Before, `eax` held `2`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x2` and is now `0xffffffff`. `rip` was `0x555555555147` and is now `0x55555555514c`. The instruction is 5 bytes long (`b8 ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 78, line 50: `cmp r10d, r11d`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x55555555514c <Search.Search_Look+5>:    cmp    r10d,r11d
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Search.Search_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `3`, with `r11d`, which holds `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x55555555514f`. The instruction is 3 bytes long (`45 39 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 78, line 51: `jg .Search_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x55555555514f <Search.Search_Look+8>:    jg     0x55555555516a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555151     <Search.Search_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514f` and is now `0x555555555151`. The instruction is 2 bytes long (`7f 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 78, line 52: `lea eax, [r10+r11]`

*add both ends*

```text
(gdb) x/i $rip
=> 0x555555555151 <Search.Search_Look+10>:    lea    eax,[r10+r11*1]
(gdb) stepi
(gdb) info registers
* rax 0x8                8                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Search.Search_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r10` holds `3` and `r11` holds `5`. The result `8` goes into `eax`.
- **Registers:**  `rax` was `0xffffffff` and is now `0x8`. `rip` was `0x555555555151` and is now `0x555555555155`. The instruction is 4 bytes long (`43 8d 04 1a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 78, line 53: `shr eax, 1`

*the half is the middle*

```text
(gdb) x/i $rip
=> 0x555555555155 <Search.Search_Look+14>:    shr    eax,1
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555157     <Search.Search_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `eax` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 1000 before = 80000 0000 0000 0000 0000 0000 0000 0100 after = 4`
- **Registers:**  `rax` was `0x8` and is now `0x4`. `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`d1 e8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 78, line 54: `cmp [rdi+rax*4], esi`

*compare with the middle*

```text
(gdb) x/i $rip
=> 0x555555555157 <Search.Search_Look+16>:    cmp    DWORD PTR [rdi+rax*4],esi
(gdb) x/4xb 0x555555558020
0x555555558020:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Search.Search_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/4xb 0x555555558020
0x555555558020:    0x3c    0x00    0x00    0x00
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `4`. It calculates `rdi+rax*4` and gets `0x555555558020`. That is the place that we call `Numbers+16`. `cmp` compares the memory at `[rdi+rax*4]`, which holds 60 (in hex `0x3c`), with `esi`, which holds 60 (in hex `0x3c`). Secretly it subtracts: 60 − 60 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`39 34 87`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Numbers+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 24 of 78, line 55: `je .Search_Done`

*found*

```text
(gdb) x/i $rip
=> 0x55555555515a <Search.Search_Look+19>:    je     0x55555555516a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555516a     <Search.Search_Done>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555185    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Search_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x55555555516a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 78, line 63: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555516a <Search.Search_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555185     <main+26>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555185`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555516a` and is now `0x555555555185`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `85 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 26 of 78, line 80: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555185 <main+26>:    lea    rdi,[rip+0x2e9c]        # 0x555555558028
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558028     93824992247848         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518c     <main+33>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558028` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555558010` and is now `0x555555558028`. `rip` was `0x555555555185` and is now `0x55555555518c`. The instruction is 7 bytes long (`48 8d 3d 9c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 78, line 81: `mov esi, 60`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555518c <main+33>:    mov    esi,0x3c
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558028     93824992247848         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555191     <main+38>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `esi`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555518c` and is now `0x555555555191`. The instruction is 5 bytes long (`be 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 78, line 82: `mov edx, eax`

*load the index*

```text
(gdb) x/i $rip
=> 0x555555555191 <main+38>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
* rdx 0x4                4                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558028     93824992247848         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555193     <main+40>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `4`. Before, `edx` held `6`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6` and is now `0x4`. `rip` was `0x555555555191` and is now `0x555555555193`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 78, line 83: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555193 <main+40>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x5                5                      ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3c               60                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558028     93824992247848         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555195     <main+42>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `4`.
- **Registers:**  `rax` was `0x4` and is now `0x0`. `rip` was `0x555555555193` and is now `0x555555555195`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 78, line 84: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555195 <main+42>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519a     <main+47>           gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 12 (in hex `0xc`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xc`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x4` and is now `0x0`. `rsi` was `0x3c` and is now `0x3`. `rdi` was `0x555555558028` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x3` and is now `0x1010`. `r11` was `0x5` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555195` and is now `0x55555555519a`. The instruction is 5 bytes long (`e8 96 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 78, line 85: `lea rdi, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x55555555519a <main+47>:    lea    rdi,[rip+0x2e6f]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a1     <main+54>           gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Numbers`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558010`. `rip` was `0x55555555519a` and is now `0x5555555551a1`. The instruction is 7 bytes long (`48 8d 3d 6f 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 78, line 86: `mov esi, 40`

*load the number*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <main+54>:    mov    esi,0x28
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a6     <main+59>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 40 (in hex `0x28`) into `esi`. That fills 4 bytes. Before, `esi` held `3`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x3` and is now `0x28`. `rip` was `0x5555555551a1` and is now `0x5555555551a6`. The instruction is 5 bytes long (`be 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 78, line 87: `mov edx, 6`

*load the count*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <main+59>:    mov    edx,0x6
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <main+64>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `6` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x6`. `rip` was `0x5555555551a6` and is now `0x5555555551ab`. The instruction is 5 bytes long (`ba 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 78, line 88: `call Search`

*search it*

```text
(gdb) x/i $rip
=> 0x5555555551ab <main+64>:    call   0x555555555140 <Search.Search_Start>
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Search.Search_Star…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551b0`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Search`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551ab` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `b0 51 55 55 55 55 00 00`. As a number that is `0x5555555551b0`.

#### Step 35 of 78, line 46: `xor r10d, r10d`

*lowest index that is possible*

```text
(gdb) x/i $rip
=> 0x555555555140 <Search.Search_Start>:    xor    r10d,r10d
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555143     <Search.Search_Star…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r10d`. Before, it held 4112 (in hex `0x1010`).
- **Registers:**  `r10` was `0x1010` and is now `0x0`. `rip` was `0x555555555140` and is now `0x555555555143`. The instruction is 3 bytes long (`45 31 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 78, line 47: `lea r11d, [rdx-1]`

*highest index that is possible*

```text
(gdb) x/i $rip
=> 0x555555555143 <Search.Search_Start+3>:    lea    r11d,[rdx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555147     <Search.Search_Look>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rdx` holds `6`. The result `5` goes into `r11d`.
- **Registers:**  `r11` was `0x7ffff7e12ac0` and is now `0x5`. `rip` was `0x555555555143` and is now `0x555555555147`. The instruction is 4 bytes long (`44 8d 5a ff`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 78, line 49: `mov eax, -1`

*expect that it is not there*

```text
(gdb) x/i $rip
=> 0x555555555147 <Search.Search_Look>:    mov    eax,0xffffffff
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514c     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `eax`. That fills 4 bytes. Before, `eax` held 12 (in hex `0xc`). That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xc` and is now `0xffffffff`. `rip` was `0x555555555147` and is now `0x55555555514c`. The instruction is 5 bytes long (`b8 ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 78, line 50: `cmp r10d, r11d`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x55555555514c <Search.Search_Look+5>:    cmp    r10d,r11d
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `0`, with `r11d`, which holds `5`. Secretly it subtracts: 0 − 5 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x55555555514f`. The instruction is 3 bytes long (`45 39 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 78, line 51: `jg .Search_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x55555555514f <Search.Search_Look+8>:    jg     0x55555555516a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555151     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514f` and is now `0x555555555151`. The instruction is 2 bytes long (`7f 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 78, line 52: `lea eax, [r10+r11]`

*add both ends*

```text
(gdb) x/i $rip
=> 0x555555555151 <Search.Search_Look+10>:    lea    eax,[r10+r11*1]
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r10` holds `0` and `r11` holds `5`. The result `5` goes into `eax`.
- **Registers:**  `rax` was `0xffffffff` and is now `0x5`. `rip` was `0x555555555151` and is now `0x555555555155`. The instruction is 4 bytes long (`43 8d 04 1a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 78, line 53: `shr eax, 1`

*the half is the middle*

```text
(gdb) x/i $rip
=> 0x555555555155 <Search.Search_Look+14>:    shr    eax,1
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555157     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `eax` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0101 before = 50000 0000 0000 0000 0000 0000 0000 0010 after = 2`
- **Registers:**  `rax` was `0x5` and is now `0x2`. `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`d1 e8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because the last bit that fell out was 1. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 78, line 54: `cmp [rdi+rax*4], esi`

*compare with the middle*

```text
(gdb) x/i $rip
=> 0x555555555157 <Search.Search_Look+16>:    cmp    DWORD PTR [rdi+rax*4],esi
(gdb) x/4xb 0x555555558018
0x555555558018:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/4xb 0x555555558018
0x555555558018:    0x1e    0x00    0x00    0x00
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `2`. It calculates `rdi+rax*4` and gets `0x555555558018`. That is the place that we call `Numbers+8`. `cmp` compares the memory at `[rdi+rax*4]`, which holds 30 (in hex `0x1e`), with `esi`, which holds 40 (in hex `0x28`). Secretly it subtracts: 30 − 40 = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`39 34 87`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Numbers+8`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 43 of 78, line 55: `je .Search_Done`

*found*

```text
(gdb) x/i $rip
=> 0x55555555515a <Search.Search_Look+19>:    je     0x55555555516a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515c     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x55555555515c`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 78, line 56: `jl .Search_Right`

*the middle is too small*

```text
(gdb) x/i $rip
=> 0x55555555515c <Search.Search_Look+21>:    jl     0x555555555164 <Search.Search_Right>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555164     <Search.Search_Righ…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Search_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555515c` and is now `0x555555555164`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 78, line 60: `lea r10d, [rax+1]`

*go on in the right half*

```text
(gdb) x/i $rip
=> 0x555555555164 <Search.Search_Right>:    lea    r10d,[rax+0x1]
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555168     <Search.Search_Righ…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `2`. The result `3` goes into `r10d`.
- **Registers:**  `r10` was `0x0` and is now `0x3`. `rip` was `0x555555555164` and is now `0x555555555168`. The instruction is 4 bytes long (`44 8d 50 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 78, line 61: `jmp .Search_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x555555555168 <Search.Search_Right+4>:    jmp    0x555555555147 <Search.Search_Look>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555147     <Search.Search_Look>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Search_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555168` and is now `0x555555555147`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 78, line 49: `mov eax, -1`

*expect that it is not there*

```text
(gdb) x/i $rip
=> 0x555555555147 <Search.Search_Look>:    mov    eax,0xffffffff
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514c     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `eax`. That fills 4 bytes. Before, `eax` held `2`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x2` and is now `0xffffffff`. `rip` was `0x555555555147` and is now `0x55555555514c`. The instruction is 5 bytes long (`b8 ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 78, line 50: `cmp r10d, r11d`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x55555555514c <Search.Search_Look+5>:    cmp    r10d,r11d
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `3`, with `r11d`, which holds `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x55555555514f`. The instruction is 3 bytes long (`45 39 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 78, line 51: `jg .Search_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x55555555514f <Search.Search_Look+8>:    jg     0x55555555516a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555151     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514f` and is now `0x555555555151`. The instruction is 2 bytes long (`7f 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 78, line 52: `lea eax, [r10+r11]`

*add both ends*

```text
(gdb) x/i $rip
=> 0x555555555151 <Search.Search_Look+10>:    lea    eax,[r10+r11*1]
(gdb) stepi
(gdb) info registers
* rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r10` holds `3` and `r11` holds `5`. The result `8` goes into `eax`.
- **Registers:**  `rax` was `0xffffffff` and is now `0x8`. `rip` was `0x555555555151` and is now `0x555555555155`. The instruction is 4 bytes long (`43 8d 04 1a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 78, line 53: `shr eax, 1`

*the half is the middle*

```text
(gdb) x/i $rip
=> 0x555555555155 <Search.Search_Look+14>:    shr    eax,1
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555157     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `eax` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 1000 before = 80000 0000 0000 0000 0000 0000 0000 0100 after = 4`
- **Registers:**  `rax` was `0x8` and is now `0x4`. `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`d1 e8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 78, line 54: `cmp [rdi+rax*4], esi`

*compare with the middle*

```text
(gdb) x/i $rip
=> 0x555555555157 <Search.Search_Look+16>:    cmp    DWORD PTR [rdi+rax*4],esi
(gdb) x/4xb 0x555555558020
0x555555558020:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/4xb 0x555555558020
0x555555558020:    0x3c    0x00    0x00    0x00
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `4`. It calculates `rdi+rax*4` and gets `0x555555558020`. That is the place that we call `Numbers+16`. `cmp` compares the memory at `[rdi+rax*4]`, which holds 60 (in hex `0x3c`), with `esi`, which holds 40 (in hex `0x28`). Secretly it subtracts: 60 − 40 = 20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`39 34 87`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Numbers+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 53 of 78, line 55: `je .Search_Done`

*found*

```text
(gdb) x/i $rip
=> 0x55555555515a <Search.Search_Look+19>:    je     0x55555555516a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515c     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x55555555515c`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 78, line 56: `jl .Search_Right`

*the middle is too small*

```text
(gdb) x/i $rip
=> 0x55555555515c <Search.Search_Look+21>:    jl     0x555555555164 <Search.Search_Right>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x5                5                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515e     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555515c` and is now `0x55555555515e`. The instruction is 2 bytes long (`7c 06`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 78, line 57: `lea r11d, [rax-1]`

*go on in the left half*

```text
(gdb) x/i $rip
=> 0x55555555515e <Search.Search_Look+23>:    lea    r11d,[rax-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x3                3                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555162     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `4`. The result `3` goes into `r11d`.
- **Registers:**  `r11` was `0x5` and is now `0x3`. `rip` was `0x55555555515e` and is now `0x555555555162`. The instruction is 4 bytes long (`44 8d 58 ff`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 78, line 58: `jmp .Search_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x555555555162 <Search.Search_Look+27>:    jmp    0x555555555147 <Search.Search_Look>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x3                3                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555147     <Search.Search_Look>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Search_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555162` and is now `0x555555555147`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 78, line 49: `mov eax, -1`

*expect that it is not there*

```text
(gdb) x/i $rip
=> 0x555555555147 <Search.Search_Look>:    mov    eax,0xffffffff
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x3                3                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514c     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `eax`. That fills 4 bytes. Before, `eax` held `4`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x4` and is now `0xffffffff`. `rip` was `0x555555555147` and is now `0x55555555514c`. The instruction is 5 bytes long (`b8 ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 78, line 50: `cmp r10d, r11d`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x55555555514c <Search.Search_Look+5>:    cmp    r10d,r11d
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x3                3                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `3`, with `r11d`, which holds `3`. Secretly it subtracts: 3 − 3 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x55555555514f`. The instruction is 3 bytes long (`45 39 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 78, line 51: `jg .Search_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x55555555514f <Search.Search_Look+8>:    jg     0x55555555516a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x3                3                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555151     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514f` and is now `0x555555555151`. The instruction is 2 bytes long (`7f 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 78, line 52: `lea eax, [r10+r11]`

*add both ends*

```text
(gdb) x/i $rip
=> 0x555555555151 <Search.Search_Look+10>:    lea    eax,[r10+r11*1]
(gdb) stepi
(gdb) info registers
* rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x3                3                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r10` holds `3` and `r11` holds `3`. The result `6` goes into `eax`.
- **Registers:**  `rax` was `0xffffffff` and is now `0x6`. `rip` was `0x555555555151` and is now `0x555555555155`. The instruction is 4 bytes long (`43 8d 04 1a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 78, line 53: `shr eax, 1`

*the half is the middle*

```text
(gdb) x/i $rip
=> 0x555555555155 <Search.Search_Look+14>:    shr    eax,1
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x3                3                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555157     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `eax` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0110 before = 60000 0000 0000 0000 0000 0000 0000 0011 after = 3`
- **Registers:**  `rax` was `0x6` and is now `0x3`. `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`d1 e8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 78, line 54: `cmp [rdi+rax*4], esi`

*compare with the middle*

```text
(gdb) x/i $rip
=> 0x555555555157 <Search.Search_Look+16>:    cmp    DWORD PTR [rdi+rax*4],esi
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x3                3                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x32    0x00    0x00    0x00
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `3`. It calculates `rdi+rax*4` and gets `0x55555555801c`. That is the place that we call `Numbers+12`. `cmp` compares the memory at `[rdi+rax*4]`, which holds 50 (in hex `0x32`), with `esi`, which holds 40 (in hex `0x28`). Secretly it subtracts: 50 − 40 = 10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`39 34 87`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801c` (`Numbers+12`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 63 of 78, line 55: `je .Search_Done`

*found*

```text
(gdb) x/i $rip
=> 0x55555555515a <Search.Search_Look+19>:    je     0x55555555516a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x3                3                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515c     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x55555555515c`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 78, line 56: `jl .Search_Right`

*the middle is too small*

```text
(gdb) x/i $rip
=> 0x55555555515c <Search.Search_Look+21>:    jl     0x555555555164 <Search.Search_Right>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x3                3                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515e     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555515c` and is now `0x55555555515e`. The instruction is 2 bytes long (`7c 06`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 78, line 57: `lea r11d, [rax-1]`

*go on in the left half*

```text
(gdb) x/i $rip
=> 0x55555555515e <Search.Search_Look+23>:    lea    r11d,[rax-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x2                2                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555162     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds `3`. The result `2` goes into `r11d`.
- **Registers:**  `r11` was `0x3` and is now `0x2`. `rip` was `0x55555555515e` and is now `0x555555555162`. The instruction is 4 bytes long (`44 8d 58 ff`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 78, line 58: `jmp .Search_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x555555555162 <Search.Search_Look+27>:    jmp    0x555555555147 <Search.Search_Look>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x2                2                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555147     <Search.Search_Look>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Search_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555162` and is now `0x555555555147`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 78, line 49: `mov eax, -1`

*expect that it is not there*

```text
(gdb) x/i $rip
=> 0x555555555147 <Search.Search_Look>:    mov    eax,0xffffffff
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x2                2                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514c     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `eax`. That fills 4 bytes. Before, `eax` held `3`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x3` and is now `0xffffffff`. `rip` was `0x555555555147` and is now `0x55555555514c`. The instruction is 5 bytes long (`b8 ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 78, line 50: `cmp r10d, r11d`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x55555555514c <Search.Search_Look+5>:    cmp    r10d,r11d
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x2                2                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Search.Search_Look…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `3`, with `r11d`, which holds `2`. Secretly it subtracts: 3 − 2 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x55555555514f`. The instruction is 3 bytes long (`45 39 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 78, line 51: `jg .Search_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x55555555514f <Search.Search_Look+8>:    jg     0x55555555516a <Search.Search_Done>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x2                2                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555516a     <Search.Search_Done>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Search_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555514f` and is now `0x55555555516a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 78, line 63: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555516a <Search.Search_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x2                2                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b0     <main+69>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551b0`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555516a` and is now `0x5555555551b0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `b0 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 71 of 78, line 89: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <main+69>:    lea    rdi,[rip+0x2e71]        # 0x555555558028
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x2                2                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558028     93824992247848         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b7     <main+76>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558028` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555558010` and is now `0x555555558028`. `rip` was `0x5555555551b0` and is now `0x5555555551b7`. The instruction is 7 bytes long (`48 8d 3d 71 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 78, line 90: `mov esi, 40`

*load the number*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <main+76>:    mov    esi,0x28
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x2                2                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558028     93824992247848         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551bc     <main+81>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 40 (in hex `0x28`) into `esi`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x5555555551b7` and is now `0x5555555551bc`. The instruction is 5 bytes long (`be 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 78, line 91: `mov edx, eax`

*load the index*

```text
(gdb) x/i $rip
=> 0x5555555551bc <main+81>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x2                2                      ds     0x0                0
* rdx 0xffffffff         4294967295             r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558028     93824992247848         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551be     <main+83>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0xffffffff` (with a sign that is -1). Before, `edx` held `6`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6` and is now `0xffffffff`. `rip` was `0x5555555551bc` and is now `0x5555555551be`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 78, line 92: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551be <main+83>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x0                0                      r11 0x2                2                      ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558028     93824992247848         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c0     <main+85>           gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xffffffff` (with a sign that is -1).
- **Registers:**  `rax` was `0xffffffff` and is now `0x0`. `rip` was `0x5555555551be` and is now `0x5555555551c0`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 78, line 93: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551c0 <main+85>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551c5
(gdb) continue
(gdb) info registers
* rax 0xd                13                   * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c5     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rdx` was `0xffffffff` and is now `0x0`. `rsi` was `0x28` and is now `0x7fffffffe801`. `rdi` was `0x555555558028` and is now `0x7fffffffe7d0`. `r8` was `0xa` and is now `0x0`. `r9` was `0x0` and is now `0x1`. `r10` was `0x3` and is now `0x1`. `r11` was `0x2` and is now `0x0`. `rip` was `0x5555555551c0` and is now `0x5555555551c5`. The instruction is 5 bytes long (`e8 6b fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 76 of 78, line 95: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c7     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 13 (in hex `0xd`).
- **Registers:**  `rax` was `0xd` and is now `0x0`. `rip` was `0x5555555551c5` and is now `0x5555555551c7`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 78, line 96: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551c7 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551cb     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555516b    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551c7` and is now `0x5555555551cb`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 78 of 78, line 97: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551cb <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555516b
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0x1046ade697309129
(gdb) x/38xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x32    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558028:    0x25    0x64    0x3a    0x20    0x69    0x6e    0x64    0x65
0x555555558030:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551cb` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `insertion.asm`: the source code

```nasm
;
; FILE: insertion.asm
;
; DESCRIPTION:
; Sorts like a hand of cards.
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
Form:
  db        "%d ", 0                                            ; one number
Numbers:
  dd        50, 20, 80, 10, 60, 30                              ; six numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows all numbers of a list in one line.
;
; @details It ends the line, too.
;
; @param   rdi  address of the list
; @param   esi  how many numbers
; @retval  None
;
Show_List:
.Show_List_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  mov       rbx, rdi                                            ; keep the address
  mov       r12d, esi                                           ; keep the count
  mov       r13d, 0                                             ; begin with number 0
.Show_List_Next:
  lea       rdi, [Form]                                         ; load address of the line
  mov       esi, [rbx+r13*4]                                    ; load one number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       r13d                                                ; go to the next one
  cmp       r13d, r12d                                          ; compare with the count
  jl        .Show_List_Next                                     ; repeat for all
  mov       edi, 10                                             ; load the letter
  call      putchar wrt ..plt                                   ; end the line
.Show_List_Pop_Registers:
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts one number at its place among the numbers before it.
;
; @details Larger numbers move one place back.
;
; @param   rdi  address of the list
; @param   esi  index of the number
; @retval  None
;
Put_In:
.Put_In_Start:
  mov       r10d, esi                                           ; begin at its own place
  mov       eax, [rdi+r10*4]                                    ; take the number out
.Put_In_Look:
  cmp       r10d, 0                                             ; is this the front?
  je        .Put_In_Store                                       ; yes, put it here
  mov       r11d, [rdi+r10*4-4]                                 ; load the one before
  cmp       r11d, eax                                           ; is it larger?
  jle       .Put_In_Store                                       ; no, put the number here
  mov       [rdi+r10*4], r11d                                   ; move it one place back
  dec       r10d                                                ; go one place forward
  jmp       .Put_In_Look                                        ; look again
.Put_In_Store:
  mov       [rdi+r10*4], eax                                    ; put the number down
  ret                                                           ; return to caller

;
; @brief   Sorts six numbers and shows every round.
;
; @details In front of number r14d everything is sorted already.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      r14                                                 ; push r14 to the stack
  mov       r14d, 1                                             ; one card alone is always sorted
.main_Next:
  lea       rdi, [Numbers]                                      ; load address of the list
  mov       esi, r14d                                           ; load the number of the card
  call      Put_In                                              ; put it at its place
  lea       rdi, [Numbers]                                      ; load address of the list
  mov       esi, 6                                              ; load the count
  call      Show_List                                           ; show it
  inc       r14d                                                ; go to the next card
  cmp       r14d, 6                                             ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       r14                                                 ; pop r14 from the stack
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
| 24       | `Form:`                                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 25       | `db "%d ", 0`                                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 26       | `Numbers:`                                                | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 27       | `dd 50, 20, 80, 10, 60, 30`                               | It writes 6 numbers into memory. `dd` means 4 bytes for each number. |
| 33       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `Show_List:`                                              | The function `Show_List` begins here. What it does: Shows all numbers of a list in one line. |
| 45       | `.Show_List_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_List_Push_Registers`. |
| 46       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 48       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 49       | `mov rbx, rdi`                                            | It copies the number in `rdi` into `rbx`. `rdi` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 50       | `mov r12d, esi`                                           | It copies the number in `esi` into `r12d`. `esi` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 51       | `mov r13d, 0`                                             | It puts the number 0 into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 52       | `.Show_List_Next:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_List_Next`. |
| 53       | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `mov esi, [rbx+r13*4]`                                    | It goes to the memory at the address in `rbx` plus `r13` times 4, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 55       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 56       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 57       | `inc r13d`                                                | It adds 1 to `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 58       | `cmp r13d, r12d`                                          | It compares the number in `r13d` (4 bytes) with the number in `r12d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 59       | `jl .Show_List_Next`                                      | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Show_List_Next`. If no, it simply goes on with the next line. |
| 60       | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 61       | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 62       | `.Show_List_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_List_Pop_Registers`. |
| 63       | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 64       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 65       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 66       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 77       | `Put_In:`                                                 | The function `Put_In` begins here. What it does: Puts one number at its place among the numbers before it. |
| 78       | `.Put_In_Start:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_In_Start`. |
| 79       | `mov r10d, esi`                                           | It copies the number in `esi` into `r10d`. `esi` keeps its number, the old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 80       | `mov eax, [rdi+r10*4]`                                    | It goes to the memory at the address in `rdi` plus `r10` times 4, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 81       | `.Put_In_Look:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_In_Look`. |
| 82       | `cmp r10d, 0`                                             | It compares the number in `r10d` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 83       | `je .Put_In_Store`                                        | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Put_In_Store`. If no, it simply goes on with the next line. |
| 84       | `mov r11d, [rdi+r10*4-4]`                                 | It goes to the memory at the address in `rdi` plus `r10` times 4 minus 4, reads 4 bytes and copies them into `r11d`. The memory keeps its number. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 85       | `cmp r11d, eax`                                           | It compares the number in `r11d` (4 bytes) with the number in `eax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 86       | `jle .Put_In_Store`                                       | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.Put_In_Store`. If no, it simply goes on with the next line. |
| 87       | `mov [rdi+r10*4], r11d`                                   | It copies the number in `r11d` into the memory at the address in `rdi` plus `r10` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 88       | `dec r10d`                                                | It subtracts 1 from `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 89       | `jmp .Put_In_Look`                                        | It jumps to `.Put_In_Look`, always, without a question. The program goes on there. No flag changes. |
| 90       | `.Put_In_Store:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_In_Store`. |
| 91       | `mov [rdi+r10*4], eax`                                    | It copies the number in `eax` into the memory at the address in `rdi` plus `r10` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 92       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 102      | `main:`                                                   | The function `main` begins here. What it does: Sorts six numbers and shows every round. |
| 103      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 104      | `push r14`                                                | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 105      | `mov r14d, 1`                                             | It puts the number 1 into `r14d`. The old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 106      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 107      | `lea rdi, [Numbers]`                                      | It works out the address of `Numbers` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 108      | `mov esi, r14d`                                           | It copies the number in `r14d` into `esi`. `r14d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 109      | `call Put_In`                                             | It calls the function `Put_In`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Put_In`. When `Put_In` is done, its `ret` comes back to the next line. What `Put_In` does: Puts one number at its place among the numbers before it. |
| 110      | `lea rdi, [Numbers]`                                      | It works out the address of `Numbers` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 111      | `mov esi, 6`                                              | It puts the number 6 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 112      | `call Show_List`                                          | It calls the function `Show_List`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_List`. When `Show_List` is done, its `ret` comes back to the next line. What `Show_List` does: Shows all numbers of a list in one line. |
| 113      | `inc r14d`                                                | It adds 1 to `r14d` (4 bytes). Writing to `r14d` sets the upper half of `r14` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 114      | `cmp r14d, 6`                                             | It compares the number in `r14d` (4 bytes) with the number 6. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 115      | `jl .main_Next`                                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 116      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 117      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 118      | `pop r14`                                                 | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 119      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 125      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `insertion` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK057
$ nasm -f elf64 insertion.asm
$ gcc insertion.o -o insertion
$ gdb -q ./insertion
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00005555555551b0 in main ()
(gdb) x/i $rip
=> 0x5555555551b0 <main>:    push   r14
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 57 insertion
```

#### Step 1 of 423, line 104: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <main>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b2     <main+2>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0x7ffff7ffd000` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x5555555551b0` and is now `0x5555555551b2`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 d0 ff f7 ff 7f 00 00`. As a number that is `0x7ffff7ffd000`.

#### Step 2 of 423, line 105: `mov r14d, 1`

*one card alone is always sorted*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <main+2>:    mov    r14d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                    * r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b8     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `1` into `r14d`. That fills 4 bytes. Before, `r14d` held `0xf7ffd000`. That old number is gone now. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x7ffff7ffd000` and is now `0x1`. `rip` was `0x5555555551b2` and is now `0x5555555551b8`. The instruction is 6 bytes long (`41 be 01 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 423, line 107: `lea rdi, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x5555555551b8 <main.main_Next>:    lea    rdi,[rip+0x2e55]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551bf     <main.main_Next+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Numbers`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558014`. `rip` was `0x5555555551b8` and is now `0x5555555551bf`. The instruction is 7 bytes long (`48 8d 3d 55 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 423, line 108: `mov esi, r14d`

*load the number of the card*

```text
(gdb) x/i $rip
=> 0x5555555551bf <main.main_Next+7>:    mov    esi,r14d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c2     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `r14d` into `esi`. The number is `1`. Before, `esi` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `r14d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x1`. `rip` was `0x5555555551bf` and is now `0x5555555551c2`. The instruction is 3 bytes long (`44 89 f6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 423, line 109: `call Put_In`

*put it at its place*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <main.main_Next+10>:    call   0x55555555518b <Put_In.Put_In_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555518b     <Put_In.Put_In_Star…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551c7`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Put_In`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551c2` and is now `0x55555555518b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `c7 51 55 55 55 55 00 00`. As a number that is `0x5555555551c7`.

#### Step 6 of 423, line 79: `mov r10d, esi`

*begin at its own place*

```text
(gdb) x/i $rip
=> 0x55555555518b <Put_In.Put_In_Start>:    mov    r10d,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555518e     <Put_In.Put_In_Star…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `esi` into `r10d`. The number is `1`. Before, `r10d` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0x1`. `rip` was `0x55555555518b` and is now `0x55555555518e`. The instruction is 3 bytes long (`41 89 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 423, line 80: `mov eax, [rdi+r10*4]`

*take the number out*

```text
(gdb) x/i $rip
=> 0x55555555518e <Put_In.Put_In_Start+3>:    mov    eax,DWORD PTR [rdi+r10*4]
(gdb) x/4xb 0x555555558018
0x555555558018:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555192     <Put_In.Put_In_Look>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/4xb 0x555555558018
0x555555558018:    0x14    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558014` and `r10` holds `1`. It calculates `rdi+r10*4` and gets `0x555555558018`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rdi+r10*4]` into `eax`. The number is 20 (in hex `0x14`). Before, `eax` held `0xf7e19de8`. That old number is gone now. The memory at `[rdi+r10*4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x14`. `rip` was `0x55555555518e` and is now `0x555555555192`. The instruction is 4 bytes long (`42 8b 04 97`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Numbers+4`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 8 of 423, line 82: `cmp r10d, 0`

*is this the front?*

```text
(gdb) x/i $rip
=> 0x555555555192 <Put_In.Put_In_Look>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555196     <Put_In.Put_In_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r10d`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555192` and is now `0x555555555196`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 423, line 83: `je .Put_In_Store`

*yes, put it here*

```text
(gdb) x/i $rip
=> 0x555555555196 <Put_In.Put_In_Look+4>:    je     0x5555555551ab <Put_In.Put_In_Store>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555198     <Put_In.Put_In_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555196` and is now `0x555555555198`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 423, line 84: `mov r11d, [rdi+r10*4-4]`

*load the one before*

```text
(gdb) x/i $rip
=> 0x555555555198 <Put_In.Put_In_Look+6>:    mov    r11d,DWORD PTR [rdi+r10*4-0x4]
(gdb) x/4xb 0x555555558014
0x555555558014:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224       * r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555519d     <Put_In.Put_In_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/4xb 0x555555558014
0x555555558014:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558014` and `r10` holds `1`. It calculates `rdi+r10*4-0x4` and gets `0x555555558014`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rdi+r10*4-4]` into `r11d`. The number is 50 (in hex `0x32`). Before, `r11d` held 515 (in hex `0x203`). That old number is gone now. The memory at `[rdi+r10*4-4]` still holds its number, because `mov` only copies. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x203` and is now `0x32`. `rip` was `0x555555555198` and is now `0x55555555519d`. The instruction is 5 bytes long (`46 8b 5c 97 fc`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Numbers`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 11 of 423, line 85: `cmp r11d, eax`

*is it larger?*

```text
(gdb) x/i $rip
=> 0x55555555519d <Put_In.Put_In_Look+11>:    cmp    r11d,eax
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551a0     <Put_In.Put_In_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r11d`, which holds 50 (in hex `0x32`), with `eax`, which holds 20 (in hex `0x14`). Secretly it subtracts: 50 − 20 = 30. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555519d` and is now `0x5555555551a0`. The instruction is 3 bytes long (`41 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 423, line 86: `jle .Put_In_Store`

*no, put the number here*

```text
(gdb) x/i $rip
=> 0x5555555551a0 <Put_In.Put_In_Look+14>:    jle    0x5555555551ab <Put_In.Put_In_Store>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551a2     <Put_In.Put_In_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551a0` and is now `0x5555555551a2`. The instruction is 2 bytes long (`7e 09`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 423, line 87: `mov [rdi+r10*4], r11d`

*move it one place back*

```text
(gdb) x/i $rip
=> 0x5555555551a2 <Put_In.Put_In_Look+16>:    mov    DWORD PTR [rdi+r10*4],r11d
(gdb) x/4xb 0x555555558018
0x555555558018:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551a6     <Put_In.Put_In_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/4xb 0x555555558018
0x555555558018:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558014` and `r10` holds `1`. It calculates `rdi+r10*4` and gets `0x555555558018`. That is the place that we call `Numbers+4`. It copies 4 bytes from `r11d` into the memory at `[rdi+r10*4]`. The number is 50 (in hex `0x32`). Before, the memory at `[rdi+r10*4]` held 20 (in hex `0x14`). That old number is gone now. `r11d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a2` and is now `0x5555555551a6`. The instruction is 4 bytes long (`46 89 1c 97`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558018` (`Numbers+4`) were `14 00 00 00` and are now `32 00 00 00`. The lowest byte stands first. As a number that is 50 (in hex `0x32`).

#### Step 14 of 423, line 88: `dec r10d`

*go one place forward*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <Put_In.Put_In_Look+20>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551a9     <Put_In.Put_In_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r10d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r10` was `0x1` and is now `0x0`. `rip` was `0x5555555551a6` and is now `0x5555555551a9`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 423, line 89: `jmp .Put_In_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x5555555551a9 <Put_In.Put_In_Look+23>:    jmp    0x555555555192 <Put_In.Put_In_Look>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555192     <Put_In.Put_In_Look>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** This jump asks nothing. It always goes to `.Put_In_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x5555555551a9` and is now `0x555555555192`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 423, line 82: `cmp r10d, 0`

*is this the front?*

```text
(gdb) x/i $rip
=> 0x555555555192 <Put_In.Put_In_Look>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555196     <Put_In.Put_In_Look…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r10d`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555192` and is now `0x555555555196`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 423, line 83: `je .Put_In_Store`

*yes, put it here*

```text
(gdb) x/i $rip
=> 0x555555555196 <Put_In.Put_In_Look+4>:    je     0x5555555551ab <Put_In.Put_In_Store>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551ab     <Put_In.Put_In_Stor…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Put_In_Store`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555196` and is now `0x5555555551ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 423, line 91: `mov [rdi+r10*4], eax`

*put the number down*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Put_In.Put_In_Store>:    mov    DWORD PTR [rdi+r10*4],eax
(gdb) x/4xb 0x555555558014
0x555555558014:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551af     <Put_In.Put_In_Stor…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/4xb 0x555555558014
0x555555558014:    0x14    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558014` and `r10` holds `0`. It calculates `rdi+r10*4` and gets `0x555555558014`. That is the place that we call `Numbers`. It copies 4 bytes from `eax` into the memory at `[rdi+r10*4]`. The number is 20 (in hex `0x14`). Before, the memory at `[rdi+r10*4]` held 50 (in hex `0x32`). That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551ab` and is now `0x5555555551af`. The instruction is 4 bytes long (`42 89 04 97`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558014` (`Numbers`) were `32 00 00 00` and are now `14 00 00 00`. The lowest byte stands first. As a number that is 20 (in hex `0x14`).

#### Step 19 of 423, line 92: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551af <Put_In.Put_In_Store+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c7     <main.main_Next+15>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551c7`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x5555555551af` and is now `0x5555555551c7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `c7 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 20 of 423, line 110: `lea rdi, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x5555555551c7 <main.main_Next+15>:    lea    rdi,[rip+0x2e46]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ce     <main.main_Next+22>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Numbers`.
- **Registers:**  `rip` was `0x5555555551c7` and is now `0x5555555551ce`. The instruction is 7 bytes long (`48 8d 3d 46 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 423, line 111: `mov esi, 6`

*load the count*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main.main_Next+22>:    mov    esi,0x6
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551d3     <main.main_Next+27>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `6` into `esi`. That fills 4 bytes. Before, `esi` held `1`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0x6`. `rip` was `0x5555555551ce` and is now `0x5555555551d3`. The instruction is 5 bytes long (`be 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 423, line 112: `call Show_List`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551d3 <main.main_Next+27>:    call   0x555555555150 <Show_List.Show_List_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555150     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551d8    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551d8`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_List`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551d3` and is now `0x555555555150`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `d8 51 55 55 55 55 00 00`. As a number that is `0x5555555551d8`.

#### Step 23 of 423, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555150 <Show_List.Show_List_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555151     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555150` and is now `0x555555555151`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 24 of 423, line 47: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555151 <Show_List.Show_List_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555153     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9a8:    0x00005555555551d8    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a0` becomes `0x7fffffffe998`. Then the number `0x7fffffffeae8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555151` and is now `0x555555555153`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `e8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeae8`.

#### Step 25 of 423, line 48: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555153 <Show_List.Show_List_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555155     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe998` becomes `0x7fffffffe990`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe990`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 26 of 423, line 49: `mov rbx, rdi`

*keep the address*

```text
(gdb) x/i $rip
=> 0x555555555155 <Show_List.Show_List_Push_Registers+5>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555158     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x555555558014`. Before, `rbx` held `0`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558014`. `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 423, line 50: `mov r12d, esi`

*keep the count*

```text
(gdb) x/i $rip
=> 0x555555555158 <Show_List.Show_List_Push_Registers+8>:    mov    r12d,esi
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944      * r12 0x6                6                      es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515b     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `esi` into `r12d`. The number is `6`. Before, `r12d` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `esi` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeae8` and is now `0x6`. `rip` was `0x555555555158` and is now `0x55555555515b`. The instruction is 3 bytes long (`41 89 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 423, line 51: `mov r13d, 0`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x55555555515b <Show_List.Show_List_Push_Registers+11>:    mov    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x6                6                      es     0x0                0
  rsi 0x6                6                    * r13 0x0                0                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `0` into `r13d`. That fills 4 bytes. Before, `r13d` held `1`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x55555555515b` and is now `0x555555555161`. The instruction is 6 bytes long (`41 bd 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 423, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x6                6                      es     0x0                0
  rsi 0x6                6                      r13 0x0                0                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x555555558014` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 423, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558014
0x555555558014:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x6                6                      es     0x0                0
* rsi 0x14               20                     r13 0x0                0                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x555555558014
0x555555558014:    0x14    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `0`. It calculates `rbx+r13*4` and gets `0x555555558014`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 20 (in hex `0x14`). Before, `esi` held `6`. That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x6` and is now `0x14`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Numbers`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 31 of 423, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x32               50                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x6                6                      es     0x0                0
  rsi 0x14               20                     r13 0x0                0                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 20 (in hex `0x14`).
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 423, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7e0     140737488349152        r13 0x0                0                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
* r8  0x3                3                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x555555557db8` and is now `0x0`. `rdx` was `0x7fffffffeaf8` and is now `0x0`. `rsi` was `0x14` and is now `0x7fffffffe7e0`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `r8` was `0x7ffff7e12680` and is now `0x3`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x32` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 423, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152      * r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 423, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `1`, with `r12d`, which holds `6`. Secretly it subtracts: 1 − 6 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 423, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 423, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 423, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558018
0x555555558018:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x555555558018
0x555555558018:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `1`. It calculates `rbx+r13*4` and gets `0x555555558018`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 50 (in hex `0x32`). Before, `esi` held `0xffffe7e0` (with a sign that is -6176). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7e0` and is now `0x32`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Numbers+4`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 38 of 423, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 423, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x32` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `r8` was `0x3` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 423, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153      * r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r13` was `0x1` and is now `0x2`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 423, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `2`, with `r12d`, which holds `6`. Secretly it subtracts: 2 − 6 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 423, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 423, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x2                2                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 423, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x50               80                     r13 0x2                2                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x50    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `2`. It calculates `rbx+r13*4` and gets `0x55555555801c`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 80 (in hex `0x50`). Before, `esi` held `0xffffe7e1` (with a sign that is -6175). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0x50`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801c` (`Numbers+8`): `50 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 80 (in hex `0x50`).

#### Step 45 of 423, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x50               80                     r13 0x2                2                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 423, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x2                2                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x50` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 423, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153      * r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r13` was `0x2` and is now `0x3`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 423, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `3`, with `r12d`, which holds `6`. Secretly it subtracts: 3 − 6 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 423, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 423, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x3                3                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 423, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558020
0x555555558020:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0xa                10                     r13 0x3                3                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x555555558020
0x555555558020:    0x0a    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `3`. It calculates `rbx+r13*4` and gets `0x555555558020`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 10 (in hex `0xa`). Before, `esi` held `0xffffe7e1` (with a sign that is -6175). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0xa`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Numbers+12`): `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 52 of 423, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0xa                10                     r13 0x3                3                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 423, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x3                3                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0xa` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 423, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153      * r13 0x4                4                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r13` was `0x3` and is now `0x4`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 423, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x4                4                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `4`, with `r12d`, which holds `6`. Secretly it subtracts: 4 − 6 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 423, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x4                4                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 423, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x4                4                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 423, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558024
0x555555558024:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x3c               60                     r13 0x4                4                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x555555558024
0x555555558024:    0x3c    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `4`. It calculates `rbx+r13*4` and gets `0x555555558024`. That is the place that we call `Numbers+16`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 60 (in hex `0x3c`). Before, `esi` held `0xffffe7e1` (with a sign that is -6175). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0x3c`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558024` (`Numbers+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 59 of 423, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x3c               60                     r13 0x4                4                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 423, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x4                4                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x3c` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 423, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153      * r13 0x5                5                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `r13` was `0x4` and is now `0x5`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 423, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x5                5                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `5`, with `r12d`, which holds `6`. Secretly it subtracts: 5 − 6 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 423, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x5                5                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555161     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555161`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 423, line 53: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555161 <Show_List.Show_List_Next>:    lea    rdi,[rip+0x2ea8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x5                5                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558010`. `rip` was `0x555555555161` and is now `0x555555555168`. The instruction is 7 bytes long (`48 8d 3d a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 423, line 54: `mov esi, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_List.Show_List_Next+7>:    mov    esi,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x555555558028
0x555555558028:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x1e               30                     r13 0x5                5                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x555555558028
0x555555558028:    0x1e    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014` and `r13` holds `5`. It calculates `rbx+r13*4` and gets `0x555555558028`. That is the place that we call `Numbers+20`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `esi`. The number is 30 (in hex `0x1e`). Before, `esi` held `0xffffe7e1` (with a sign that is -6175). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0x1e`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`42 8b 34 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558028` (`Numbers+20`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 66 of 423, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_List.Show_List_Next+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x1e               30                     r13 0x5                5                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 423, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_List.Show_List_Next+13>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x5                5                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x1e` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 423, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_List.Show_List_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153      * r13 0x6                6                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555176     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `r13` was `0x5` and is now `0x6`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 423, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_List.Show_List_Next+21>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x6                6                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555179     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `6`, with `r12d`, which holds `6`. Secretly it subtracts: 6 − 6 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 423, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_List.Show_List_Next+24>:    jl     0x555555555161 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x6                6                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555517b     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555179` and is now `0x55555555517b`. The instruction is 2 bytes long (`7c e6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 423, line 60: `mov edi, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x55555555517b <Show_List.Show_List_Next+26>:    mov    edi,0xa
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x6                6                      fs     0x0                0
* rdi 0xa                10                     r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555180     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7b0` (with a sign that is -6224). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0xa`. `rip` was `0x55555555517b` and is now `0x555555555180`. The instruction is 5 bytes long (`bf 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 423, line 61: `call putchar wrt ..plt`

*end the line*

```text
(gdb) x/i $rip
=> 0x555555555180 <Show_List.Show_List_Next+31>:    call   0x555555555030 <putchar@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555185
(gdb) continue
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
* rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
* rdx 0x7ffff7e14750     140737352124240        r12 0x6                6                      es     0x0                0
* rsi 0x555555559023     93824992251939         r13 0x6                6                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555185     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0xa`. `rcx` was `0x0` and is now `0x7ffff7e14750`. `rdx` was `0x0` and is now `0x7ffff7e14750`. `rsi` was `0x7fffffffe7e1` and is now `0x555555559023`. `rdi` was `0xa` and is now `0x7ffff7e13580`. `rip` was `0x555555555180` and is now `0x555555555185`. The instruction is 5 bytes long (`e8 ab fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 423, line 63: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555185 <Show_List.Show_List_Pop_Registers>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x6                6                      es     0x0                0
  rsi 0x555555559023     93824992251939       * r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555187     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9a8:    0x00005555555551d8    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe990` becomes `0x7fffffffe998`.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `r13` was `0x6` and is now `0x1`. `rip` was `0x555555555185` and is now `0x555555555187`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe990`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 74 of 423, line 64: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555187 <Show_List.Show_List_Pop_Registers+2>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240      * r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559023     93824992251939         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555189     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551d8
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeae8`. Then `rsp` becomes 8 larger: `0x7fffffffe998` becomes `0x7fffffffe9a0`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `r12` was `0x6` and is now `0x7fffffffeae8`. `rip` was `0x555555555187` and is now `0x555555555189`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `e8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 75 of 423, line 65: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555189 <Show_List.Show_List_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559023     93824992251939         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555518a     <Show_List.Show_Lis…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551d8    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rbx` was `0x555555558014` and is now `0x0`. `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555189` and is now `0x55555555518a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 76 of 423, line 66: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555518a <Show_List.Show_List_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559023     93824992251939         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551d8     <main.main_Next+32>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551d8`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555518a` and is now `0x5555555551d8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `d8 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 77 of 423, line 113: `inc r14d`

*go to the next card*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <main.main_Next+32>:    inc    r14d
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559023     93824992251939         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680      * r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551db     <main.main_Next+35>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `r14d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r14` was `0x1` and is now `0x2`. `rip` was `0x5555555551d8` and is now `0x5555555551db`. The instruction is 3 bytes long (`41 ff c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 423, line 114: `cmp r14d, 6`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x5555555551db <main.main_Next+35>:    cmp    r14d,0x6
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559023     93824992251939         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551df     <main.main_Next+39>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r14d`, which holds `2`, with the number `6`. Secretly it subtracts: 2 − 6 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551db` and is now `0x5555555551df`. The instruction is 4 bytes long (`41 83 fe 06`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 423, line 115: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551df <main.main_Next+39>:    jl     0x5555555551b8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559023     93824992251939         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b8     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551df` and is now `0x5555555551b8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 423, line 107: `lea rdi, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x5555555551b8 <main.main_Next>:    lea    rdi,[rip+0x2e55]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559023     93824992251939         r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551bf     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Numbers`.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x555555558014`. `rip` was `0x5555555551b8` and is now `0x5555555551bf`. The instruction is 7 bytes long (`48 8d 3d 55 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 423, line 108: `mov esi, r14d`

*load the number of the card*

```text
(gdb) x/i $rip
=> 0x5555555551bf <main.main_Next+7>:    mov    esi,r14d
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c2     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x00007ffff7ffd000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `r14d` into `esi`. The number is `2`. Before, `esi` held `0x55559023`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x555555559023` and is now `0x2`. `rip` was `0x5555555551bf` and is now `0x5555555551c2`. The instruction is 3 bytes long (`44 89 f6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 423, line 109: `call Put_In`

*put it at its place*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <main.main_Next+10>:    call   0x55555555518b <Put_In.Put_In_Start>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555518b     <Put_In.Put_In_Star…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551c7`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Put_In`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551c2` and is now `0x55555555518b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `c7 51 55 55 55 55 00 00`. As a number that is `0x5555555551c7`.

#### Step 83 of 423, line 79: `mov r10d, esi`

*begin at its own place*

```text
(gdb) x/i $rip
=> 0x55555555518b <Put_In.Put_In_Start>:    mov    r10d,esi
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555518e     <Put_In.Put_In_Star…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `esi` into `r10d`. The number is `2`. Before, `r10d` held `1`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x1` and is now `0x2`. `rip` was `0x55555555518b` and is now `0x55555555518e`. The instruction is 3 bytes long (`41 89 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 423, line 80: `mov eax, [rdi+r10*4]`

*take the number out*

```text
(gdb) x/i $rip
=> 0x55555555518e <Put_In.Put_In_Start+3>:    mov    eax,DWORD PTR [rdi+r10*4]
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x50               80                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555192     <Put_In.Put_In_Look>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551c7    0x00007ffff7ffd000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551b0    0x00007fffffffea20
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x50    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x555555558020:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x555555558028:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558014` and `r10` holds `2`. It calculates `rdi+r10*4` and gets `0x55555555801c`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rdi+r10*4]` into `eax`. The number is 80 (in hex `0x50`). Before, `eax` held 10 (in hex `0xa`). That old number is gone now. The memory at `[rdi+r10*4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xa` and is now `0x50`. `rip` was `0x55555555518e` and is now `0x555555555192`. The instruction is 4 bytes long (`42 8b 04 97`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801c` (`Numbers+8`): `50 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 80 (in hex `0x50`).

**This page shows the steps 1 to 84 of the 423 steps of `insertion`.** You find all of them in the extra book [42-sorting.pdf](../textbook/steps/42-sorting.pdf).

The other steps follow in [Week 58a](../WEEK058/WEEK058a.md).

---

## More Programs

The extra book [42-sorting.pdf](../textbook/steps/42-sorting.pdf) shows the steps of the other programs of this chapter, too: `broken` (125), `counting` (148), `far` (141), `fixed` (129), `merge` (130), `order` (16).

[Back to Week 57](WEEK057.md)
