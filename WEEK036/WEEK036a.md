# Week 36a: Every Line and Every Step in GDB

This is the second notebook of [Week 36](WEEK036.md), *Frames: Local Variables and rbp as a Fixed Point*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `average.asm`: the source code

```nasm
;
; FILE: average.asm
;
; DESCRIPTION:
; A function with room of its own.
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
  db        "average %d, rest %d", 10, 0                        ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calculates and shows the average of three numbers.
;
; @details sum lies at rbp-4 and rest at rbp-8.
;
; @param   edi  the first number
; @param   esi  the second number
; @param   edx  the third number
; @retval  None
;
Show_Average:
.Show_Average_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 16                                             ; room for the numbers
.Show_Average_Add:
  mov       [rbp-4], edi                                        ; sum is the first number
  add       [rbp-4], esi                                        ; add the second number
  add       [rbp-4], edx                                        ; add the third number
.Show_Average_Divide:
  mov       eax, [rbp-4]                                        ; load the sum
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, 3                                              ; three numbers
  div       ecx                                                 ; eax is the average
  mov       [rbp-8], edx                                        ; keep the rest
.Show_Average_Show:
  mov       esi, eax                                            ; load the average
  mov       edx, [rbp-8]                                        ; load the rest
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show both
.Show_Average_Pop_Registers:
  mov       rsp, rbp                                            ; release the room
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller

;
; @brief   Shows two averages.
;
; @details Each call gets a fresh frame.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, 10                                             ; load the first number
  mov       esi, 20                                             ; load the second number
  mov       edx, 60                                             ; load the third number
  call      Show_Average                                        ; calculate and show
  mov       edi, 1                                              ; load the first number
  mov       esi, 2                                              ; load the second number
  mov       edx, 5                                              ; load the third number
  call      Show_Average                                        ; calculate and show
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
| 23       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "average %d, rest %d", 10, 0`                         | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `Show_Average:`                                           | The function `Show_Average` begins here. What it does: Calculates and shows the average of three numbers. |
| 43       | `.Show_Average_Push_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Average_Push_Registers`. |
| 44       | `push rbp`                                                | It puts the number in `rbp` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 45       | `mov rbp, rsp`                                            | It copies the number in `rsp` into `rbp`. `rsp` keeps its number, the old number in `rbp` is gone. No flag changes. |
| 46       | `sub rsp, 16`                                             | It makes `rsp` 16 smaller. That takes 16 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `.Show_Average_Add:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Average_Add`. |
| 48       | `mov [rbp-4], edi`                                        | It copies the number in `edi` into the memory at the address in `rbp` minus 4 (4 bytes). The old number there is gone. No flag changes. |
| 49       | `add [rbp-4], esi`                                        | It adds the number in `esi` to the memory at the address in `rbp` minus 4 (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 50       | `add [rbp-4], edx`                                        | It adds the number in `edx` to the memory at the address in `rbp` minus 4 (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 51       | `.Show_Average_Divide:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Average_Divide`. |
| 52       | `mov eax, [rbp-4]`                                        | It goes to the memory at the address in `rbp` minus 4, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 53       | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 54       | `mov ecx, 3`                                              | It puts the number 3 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 55       | `div ecx`                                                 | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 56       | `mov [rbp-8], edx`                                        | It copies the number in `edx` into the memory at the address in `rbp` minus 8 (4 bytes). The old number there is gone. No flag changes. |
| 57       | `.Show_Average_Show:`                                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Average_Show`. |
| 58       | `mov esi, eax`                                            | It copies the number in `eax` into `esi`. `eax` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 59       | `mov edx, [rbp-8]`                                        | It goes to the memory at the address in `rbp` minus 8, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 60       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 62       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 63       | `.Show_Average_Pop_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Average_Pop_Registers`. |
| 64       | `mov rsp, rbp`                                            | It copies the number in `rbp` into `rsp`. `rbp` keeps its number, the old number in `rsp` is gone. No flag changes. |
| 65       | `pop rbp`                                                 | It takes the top number from the stack and puts it into `rbp`, then `rsp` becomes 8 larger. No flag changes. |
| 66       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 76       | `main:`                                                   | The function `main` begins here. What it does: Shows two averages. |
| 77       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 78       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 79       | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 80       | `mov esi, 20`                                             | It puts the number 20 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 81       | `mov edx, 60`                                             | It puts the number 60 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 82       | `call Show_Average`                                       | It calls the function `Show_Average`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Average`. When `Show_Average` is done, its `ret` comes back to the next line. What `Show_Average` does: Calculates and shows the average of three numbers. |
| 83       | `mov edi, 1`                                              | It puts the number 1 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 84       | `mov esi, 2`                                              | It puts the number 2 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 85       | `mov edx, 5`                                              | It puts the number 5 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 86       | `call Show_Average`                                       | It calls the function `Show_Average`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Average`. When `Show_Average` is done, its `ret` comes back to the next line. What `Show_Average` does: Calculates and shows the average of three numbers. |
| 87       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 88       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 89       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 90       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 96       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `average` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK036
$ nasm -f elf64 average.asm
$ gcc average.o -o average
$ gdb -q ./average
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555178 in main ()
(gdb) x/i $rip
=> 0x555555555178 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 36 average
```

#### Step 1 of 50, line 78: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555178 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517c     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555178` and is now `0x55555555517c`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 50, line 79: `mov edi, 10`

*load the first number*

```text
(gdb) x/i $rip
=> 0x55555555517c <main+4>:    mov    edi,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main+9>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0xa`. `rip` was `0x55555555517c` and is now `0x555555555181`. The instruction is 5 bytes long (`bf 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 50, line 80: `mov esi, 20`

*load the second number*

```text
(gdb) x/i $rip
=> 0x555555555181 <main+9>:    mov    esi,0x14
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555186     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 20 (in hex `0x14`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x14`. `rip` was `0x555555555181` and is now `0x555555555186`. The instruction is 5 bytes long (`be 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 50, line 81: `mov edx, 60`

*load the third number*

```text
(gdb) x/i $rip
=> 0x555555555186 <main+14>:    mov    edx,0x3c
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x3c               60                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518b     <main+19>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `edx`. That fills 4 bytes. Before, `edx` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeaf8` and is now `0x3c`. `rip` was `0x555555555186` and is now `0x55555555518b`. The instruction is 5 bytes long (`ba 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 50, line 82: `call Show_Average`

*calculate and show*

```text
(gdb) x/i $rip
=> 0x55555555518b <main+19>:    call   0x555555555140 <Show_Average.Show_Average_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x3c               60                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555190    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555178    0x00007fffffffea20
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555190`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Average`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555518b` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `90 51 55 55 55 55 00 00`. As a number that is `0x555555555190`.

#### Step 6 of 50, line 44: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Show_Average.Show_Average_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x3c               60                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555141     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `0x7fffffffea60` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `60 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffea60`.

#### Step 7 of 50, line 45: `mov rbp, rsp`

*the frame begins here*

```text
(gdb) x/i $rip
=> 0x555555555141 <Show_Average.Show_Average_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x3c               60                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555144     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is `0x7fffffffe9a0`. Before, `rbp` held `0x7fffffffea60`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7fffffffea60` and is now `0x7fffffffe9a0`. `rip` was `0x555555555141` and is now `0x555555555144`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 50, line 46: `sub rsp, 16`

*room for the numbers*

```text
(gdb) x/i $rip
=> 0x555555555144 <Show_Average.Show_Average_Push_Registers+4>:    sub    rsp,0x10
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x3c               60                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555148     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000000000000
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 − 16 = 0x7fffffffe990 and puts the result into `rsp`. It makes room on the stack: 16 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe990`. `rip` was `0x555555555144` and is now `0x555555555148`. The instruction is 4 bytes long (`48 83 ec 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 9 of 50, line 48: `mov [rbp-4], edi`

*sum is the first number*

```text
(gdb) x/i $rip
=> 0x555555555148 <Show_Average.Show_Average_Add>:    mov    DWORD PTR [rbp-0x4],edi
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x3c               60                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514b     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000a00000000
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x0a    0x00    0x00    0x00
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9a0`. It calculates `rbp-0x4` and gets `0x7fffffffe99c`. It copies 4 bytes from `edi` into the memory at `[rbp-4]`. The number is 10 (in hex `0xa`). Before, the memory at `[rbp-4]` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`89 7d fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe99c` were `00 00 00 00` and are now `0a 00 00 00`. The lowest byte stands first. As a number that is 10 (in hex `0xa`).

#### Step 10 of 50, line 49: `add [rbp-4], esi`

*add the second number*

```text
(gdb) x/i $rip
=> 0x55555555514b <Show_Average.Show_Average_Add+3>:    add    DWORD PTR [rbp-0x4],esi
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x3c               60                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514e     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000001e00000000
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x1e    0x00    0x00    0x00
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9a0`. It calculates `rbp-0x4` and gets `0x7fffffffe99c`. The memory at `[rbp-4]` held 10 (in hex `0xa`). `esi` holds 20 (in hex `0x14`). The processor calculates 10 + 20 = 30 and puts the result into the memory at `[rbp-4]`.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514e`. The instruction is 3 bytes long (`01 75 fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe99c` were `0a 00 00 00` and are now `1e 00 00 00`. The lowest byte stands first. As a number that is 30 (in hex `0x1e`).

#### Step 11 of 50, line 50: `add [rbp-4], edx`

*add the third number*

```text
(gdb) x/i $rip
=> 0x55555555514e <Show_Average.Show_Average_Add+6>:    add    DWORD PTR [rbp-0x4],edx
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x3c               60                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555151     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000005a00000000
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x5a    0x00    0x00    0x00
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9a0`. It calculates `rbp-0x4` and gets `0x7fffffffe99c`. The memory at `[rbp-4]` held 30 (in hex `0x1e`). `edx` holds 60 (in hex `0x3c`). The processor calculates 30 + 60 = 90 and puts the result into the memory at `[rbp-4]`.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555151`. The instruction is 3 bytes long (`01 55 fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe99c` were `1e 00 00 00` and are now `5a 00 00 00`. The lowest byte stands first. As a number that is 90 (in hex `0x5a`).

#### Step 12 of 50, line 52: `mov eax, [rbp-4]`

*load the sum*

```text
(gdb) x/i $rip
=> 0x555555555151 <Show_Average.Show_Average_Divide>:    mov    eax,DWORD PTR [rbp-0x4]
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x5a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x3c               60                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555154     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000005a00000000
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x5a    0x00    0x00    0x00
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9a0`. It calculates `rbp-0x4` and gets `0x7fffffffe99c`. It copies 4 bytes from the memory at `[rbp-4]` into `eax`. The number is 90 (in hex `0x5a`). Before, `eax` held `0xf7e19de8`. That old number is gone now. The memory at `[rbp-4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x5a`. `rip` was `0x555555555151` and is now `0x555555555154`. The instruction is 3 bytes long (`8b 45 fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe99c`: `5a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 90 (in hex `0x5a`).

#### Step 13 of 50, line 53: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x555555555154 <Show_Average.Show_Average_Divide+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555156     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000005a00000000
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 60 (in hex `0x3c`).
- **Registers:**  `rdx` was `0x3c` and is now `0x0`. `rip` was `0x555555555154` and is now `0x555555555156`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 50, line 54: `mov ecx, 3`

*three numbers*

```text
(gdb) x/i $rip
=> 0x555555555156 <Show_Average.Show_Average_Divide+5>:    mov    ecx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515b     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000005a00000000
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `3` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x55557dc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x3`. `rip` was `0x555555555156` and is now `0x55555555515b`. The instruction is 5 bytes long (`b9 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 50, line 55: `div ecx`

*eax is the average*

```text
(gdb) x/i $rip
=> 0x55555555515b <Show_Average.Show_Average_Divide+10>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515d     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000005a00000000
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 90. It is divided by `ecx`, which is 3. Division gives two results: 90 : 3 = 30, remainder 0. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x5a` and is now `0x1e`. `rip` was `0x55555555515b` and is now `0x55555555515d`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 50, line 56: `mov [rbp-8], edx`

*keep the rest*

```text
(gdb) x/i $rip
=> 0x55555555515d <Show_Average.Show_Average_Divide+12>:    mov    DWORD PTR [rbp-0x8],edx
(gdb) x/4xb 0x7fffffffe998
0x7fffffffe998:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555160     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000005a00000000
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe998
0x7fffffffe998:    0x00    0x00    0x00    0x00
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9a0`. It calculates `rbp-0x8` and gets `0x7fffffffe998`. It copies 4 bytes from `edx` into the memory at `[rbp-8]`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `edx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555515d` and is now `0x555555555160`. The instruction is 3 bytes long (`89 55 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7fffffffe998`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 17 of 50, line 58: `mov esi, eax`

*load the average*

```text
(gdb) x/i $rip
=> 0x555555555160 <Show_Average.Show_Average_Show>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555162     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000005a00000000
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is 30 (in hex `0x1e`). Before, `esi` held 20 (in hex `0x14`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x14` and is now `0x1e`. `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 50, line 59: `mov edx, [rbp-8]`

*load the rest*

```text
(gdb) x/i $rip
=> 0x555555555162 <Show_Average.Show_Average_Show+2>:    mov    edx,DWORD PTR [rbp-0x8]
(gdb) x/4xb 0x7fffffffe998
0x7fffffffe998:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555165     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000005a00000000
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe998
0x7fffffffe998:    0x00    0x00    0x00    0x00
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9a0`. It calculates `rbp-0x8` and gets `0x7fffffffe998`. It copies 4 bytes from the memory at `[rbp-8]` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbp-8]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555162` and is now `0x555555555165`. The instruction is 3 bytes long (`8b 55 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe998`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 19 of 50, line 60: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555165 <Show_Average.Show_Average_Show+5>:    lea    rdi,[rip+0x2ea4]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000005a00000000
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0xa` and is now `0x555555558010`. `rip` was `0x555555555165` and is now `0x55555555516c`. The instruction is 7 bytes long (`48 8d 3d a4 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 50, line 61: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_Average.Show_Average_Show+12>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000005a00000000
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 30 (in hex `0x1e`).
- **Registers:**  `rax` was `0x1e` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 50, line 62: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_Average.Show_Average_Show+14>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555173
(gdb) continue
(gdb) info registers
* rax 0x13               19                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Show_Average.Show_…   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000005a00000000
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rcx` was `0x3` and is now `0x0`. `rsi` was `0x1e` and is now `0x2`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 50, line 64: `mov rsp, rbp`

*release the room*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_Average.Show_Average_Pop_Registers>:    mov    rsp,rbp
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555176     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea60    0x0000555555555190
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbp` into `rsp`. The number is `0x7fffffffe9a0`. Before, `rsp` held `0x7fffffffe990`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe9a0`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 23 of 50, line 65: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_Average.Show_Average_Pop_Registers+3>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555177     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555190    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555178    0x00007fffffffea20
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7fffffffea60`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rbp` was `0x7fffffffe9a0` and is now `0x7fffffffea60`. `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555176` and is now `0x555555555177`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `60 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 50, line 66: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555177 <Show_Average.Show_Average_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555190     <main+24>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555190`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555177` and is now `0x555555555190`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `90 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 25 of 50, line 83: `mov edi, 1`

*load the first number*

```text
(gdb) x/i $rip
=> 0x555555555190 <main+24>:    mov    edi,0x1
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555195     <main+29>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7b0` (with a sign that is -6224). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x1`. `rip` was `0x555555555190` and is now `0x555555555195`. The instruction is 5 bytes long (`bf 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 50, line 84: `mov esi, 2`

*load the second number*

```text
(gdb) x/i $rip
=> 0x555555555195 <main+29>:    mov    esi,0x2
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519a     <main+34>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `2` into `esi`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555195` and is now `0x55555555519a`. The instruction is 5 bytes long (`be 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 50, line 85: `mov edx, 5`

*load the third number*

```text
(gdb) x/i $rip
=> 0x55555555519a <main+34>:    mov    edx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519f     <main+39>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `5` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x5`. `rip` was `0x55555555519a` and is now `0x55555555519f`. The instruction is 5 bytes long (`ba 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 50, line 86: `call Show_Average`

*calculate and show*

```text
(gdb) x/i $rip
=> 0x55555555519f <main+39>:    call   0x555555555140 <Show_Average.Show_Average_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551a4    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555178    0x00007fffffffea20
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551a4`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Average`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555519f` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `a4 51 55 55 55 55 00 00`. As a number that is `0x5555555551a4`.

#### Step 29 of 50, line 44: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Show_Average.Show_Average_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555141     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `0x7fffffffea60` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `60 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffea60`.

#### Step 30 of 50, line 45: `mov rbp, rsp`

*the frame begins here*

```text
(gdb) x/i $rip
=> 0x555555555141 <Show_Average.Show_Average_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555144     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is `0x7fffffffe9a0`. Before, `rbp` held `0x7fffffffea60`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7fffffffea60` and is now `0x7fffffffe9a0`. `rip` was `0x555555555141` and is now `0x555555555144`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 50, line 46: `sub rsp, 16`

*room for the numbers*

```text
(gdb) x/i $rip
=> 0x555555555144 <Show_Average.Show_Average_Push_Registers+4>:    sub    rsp,0x10
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555148     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000005a00000000
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 − 16 = 0x7fffffffe990 and puts the result into `rsp`. It makes room on the stack: 16 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe990`. `rip` was `0x555555555144` and is now `0x555555555148`. The instruction is 4 bytes long (`48 83 ec 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 32 of 50, line 48: `mov [rbp-4], edi`

*sum is the first number*

```text
(gdb) x/i $rip
=> 0x555555555148 <Show_Average.Show_Average_Add>:    mov    DWORD PTR [rbp-0x4],edi
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x5a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514b     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000100000000
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x01    0x00    0x00    0x00
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9a0`. It calculates `rbp-0x4` and gets `0x7fffffffe99c`. It copies 4 bytes from `edi` into the memory at `[rbp-4]`. The number is `1`. Before, the memory at `[rbp-4]` held 90 (in hex `0x5a`). That old number is gone now. `edi` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`89 7d fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe99c` were `5a 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 33 of 50, line 49: `add [rbp-4], esi`

*add the second number*

```text
(gdb) x/i $rip
=> 0x55555555514b <Show_Average.Show_Average_Add+3>:    add    DWORD PTR [rbp-0x4],esi
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514e     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000300000000
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x03    0x00    0x00    0x00
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9a0`. It calculates `rbp-0x4` and gets `0x7fffffffe99c`. The memory at `[rbp-4]` held `1`. `esi` holds `2`. The processor calculates 1 + 2 = 3 and puts the result into the memory at `[rbp-4]`.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514e`. The instruction is 3 bytes long (`01 75 fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe99c` were `01 00 00 00` and are now `03 00 00 00`. The lowest byte stands first. As a number that is `3`.

#### Step 34 of 50, line 50: `add [rbp-4], edx`

*add the third number*

```text
(gdb) x/i $rip
=> 0x55555555514e <Show_Average.Show_Average_Add+6>:    add    DWORD PTR [rbp-0x4],edx
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x03    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555151     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000800000000
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x08    0x00    0x00    0x00
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9a0`. It calculates `rbp-0x4` and gets `0x7fffffffe99c`. The memory at `[rbp-4]` held `3`. `edx` holds `5`. The processor calculates 3 + 5 = 8 and puts the result into the memory at `[rbp-4]`.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555151`. The instruction is 3 bytes long (`01 55 fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe99c` were `03 00 00 00` and are now `08 00 00 00`. The lowest byte stands first. As a number that is `8`.

#### Step 35 of 50, line 52: `mov eax, [rbp-4]`

*load the sum*

```text
(gdb) x/i $rip
=> 0x555555555151 <Show_Average.Show_Average_Divide>:    mov    eax,DWORD PTR [rbp-0x4]
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x08    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555154     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000800000000
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe99c
0x7fffffffe99c:    0x08    0x00    0x00    0x00
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9a0`. It calculates `rbp-0x4` and gets `0x7fffffffe99c`. It copies 4 bytes from the memory at `[rbp-4]` into `eax`. The number is `8`. Before, `eax` held 19 (in hex `0x13`). That old number is gone now. The memory at `[rbp-4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x13` and is now `0x8`. `rip` was `0x555555555151` and is now `0x555555555154`. The instruction is 3 bytes long (`8b 45 fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe99c`: `08 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `8`.

#### Step 36 of 50, line 53: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x555555555154 <Show_Average.Show_Average_Divide+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555156     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000800000000
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `5`.
- **Registers:**  `rdx` was `0x5` and is now `0x0`. `rip` was `0x555555555154` and is now `0x555555555156`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 50, line 54: `mov ecx, 3`

*three numbers*

```text
(gdb) x/i $rip
=> 0x555555555156 <Show_Average.Show_Average_Divide+5>:    mov    ecx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
* rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515b     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000800000000
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `3` into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x3`. `rip` was `0x555555555156` and is now `0x55555555515b`. The instruction is 5 bytes long (`b9 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 50, line 55: `div ecx`

*eax is the average*

```text
(gdb) x/i $rip
=> 0x55555555515b <Show_Average.Show_Average_Divide+10>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x2                2                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515d     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000800000000
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 8. It is divided by `ecx`, which is 3. Division gives two results: 8 : 3 = 2, remainder 2. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x8` and is now `0x2`. `rdx` was `0x0` and is now `0x2`. `rip` was `0x55555555515b` and is now `0x55555555515d`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 50, line 56: `mov [rbp-8], edx`

*keep the rest*

```text
(gdb) x/i $rip
=> 0x55555555515d <Show_Average.Show_Average_Divide+12>:    mov    DWORD PTR [rbp-0x8],edx
(gdb) x/4xb 0x7fffffffe998
0x7fffffffe998:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555160     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000800000002
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe998
0x7fffffffe998:    0x02    0x00    0x00    0x00
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9a0`. It calculates `rbp-0x8` and gets `0x7fffffffe998`. It copies 4 bytes from `edx` into the memory at `[rbp-8]`. The number is `2`. Before, the memory at `[rbp-8]` held `0`. That old number is gone now. `edx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555515d` and is now `0x555555555160`. The instruction is 3 bytes long (`89 55 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe998` were `00 00 00 00` and are now `02 00 00 00`. The lowest byte stands first. As a number that is `2`.

#### Step 40 of 50, line 58: `mov esi, eax`

*load the average*

```text
(gdb) x/i $rip
=> 0x555555555160 <Show_Average.Show_Average_Show>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555162     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000800000002
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `2`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 50, line 59: `mov edx, [rbp-8]`

*load the rest*

```text
(gdb) x/i $rip
=> 0x555555555162 <Show_Average.Show_Average_Show+2>:    mov    edx,DWORD PTR [rbp-0x8]
(gdb) x/4xb 0x7fffffffe998
0x7fffffffe998:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555165     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000800000002
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/4xb 0x7fffffffe998
0x7fffffffe998:    0x02    0x00    0x00    0x00
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds `0x7fffffffe9a0`. It calculates `rbp-0x8` and gets `0x7fffffffe998`. It copies 4 bytes from the memory at `[rbp-8]` into `edx`. The number is `2`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbp-8]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555162` and is now `0x555555555165`. The instruction is 3 bytes long (`8b 55 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe998`: `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 42 of 50, line 60: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555165 <Show_Average.Show_Average_Show+5>:    lea    rdi,[rip+0x2ea4]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000800000002
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555165` and is now `0x55555555516c`. The instruction is 7 bytes long (`48 8d 3d a4 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 50, line 61: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_Average.Show_Average_Show+12>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Show_Average.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000800000002
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `2`.
- **Registers:**  `rax` was `0x2` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 50, line 62: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_Average.Show_Average_Show+14>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555555173
(gdb) continue
(gdb) info registers
* rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Show_Average.Show_…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000800000002
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 18 (in hex `0x12`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x12`. `rcx` was `0x3` and is now `0x0`. `rdx` was `0x2` and is now `0x0`. `rsi` was `0x2` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `r8` was `0xa` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 50, line 64: `mov rsp, rbp`

*release the room*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_Average.Show_Average_Pop_Registers>:    mov    rsp,rbp
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555176     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea60    0x00005555555551a4
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbp` into `rsp`. The number is `0x7fffffffe9a0`. Before, `rsp` held `0x7fffffffe990`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe9a0`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 46 of 50, line 65: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_Average.Show_Average_Pop_Registers+3>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555177     <Show_Average.Show_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551a4    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555178    0x00007fffffffea20
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7fffffffea60`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rbp` was `0x7fffffffe9a0` and is now `0x7fffffffea60`. `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555176` and is now `0x555555555177`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `60 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 47 of 50, line 66: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555177 <Show_Average.Show_Average_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a4     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551a4`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555177` and is now `0x5555555551a4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `a4 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 48 of 50, line 88: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a6     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 18 (in hex `0x12`).
- **Registers:**  `rax` was `0x12` and is now `0x0`. `rip` was `0x5555555551a4` and is now `0x5555555551a6`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 50, line 89: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551aa     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555178    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551a6` and is now `0x5555555551aa`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 50 of 50, line 90: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551aa <main.main_Pop_Registers+6>:    ret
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
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555178
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0x80476c17f14f2953
(gdb) x/21xb 0x555555558010
0x555555558010:    0x61    0x76    0x65    0x72    0x61    0x67    0x65    0x20
0x555555558018:    0x25    0x64    0x2c    0x20    0x72    0x65    0x73    0x74
0x555555558020:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551aa` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `chain.asm`: the source code

```nasm
;
; FILE: chain.asm
;
; DESCRIPTION:
; Follows the frames from function to function.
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
  db        "frame %d begins %lld bytes below "                 ; first part of the line
  db        "the first one", 10, 0                              ; second part of the line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Goes from its own frame back to the first one.
;
; @details At rbp lies the rbp of the caller. That makes a chain.
;
; @param   r12  rbp of the first frame
; @retval  None
;
Show_Chain:
.Show_Chain_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  push      rbx                                                 ; push rbx to the stack
  push      r13                                                 ; push r13 to the stack
  mov       rbx, rbp                                            ; begin with this frame
  mov       r13d, 3                                             ; it is number 3
.Show_Chain_Next:
  lea       rdi, [Text]                                         ; load address of the line
  mov       rdx, r12                                            ; load the first frame
  sub       rdx, rbx                                            ; how far below is this one?
  mov       esi, r13d                                           ; load its number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show both
  mov       rbx, [rbx]                                          ; go to the frame of the caller
  dec       r13d                                                ; it has a smaller number
  jnz       .Show_Chain_Next                                    ; repeat for all three
.Show_Chain_Pop_Registers:
  pop       r13                                                 ; pop r13 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller

;
; @brief   Only makes a frame with 32 bytes and calls on.
;
; @details The frame of Show_Chain will lie below it.
;
; @param   r12  rbp of the first frame
; @retval  None
;
Middle:
.Middle_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 32                                             ; make room
.Middle_Call:
  call      Show_Chain                                          ; show all frames
.Middle_Pop_Registers:
  leave                                                         ; release the room and pop rbp
  ret                                                           ; return to caller

;
; @brief   Makes the first frame.
;
; @details r12 keeps its rbp.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; make room, 48 bytes with r12
  mov       r12, rbp                                            ; keep the first frame
.main_Call:
  call      Middle                                              ; go one step deeper
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbp                                                 ; pop rbp from the stack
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
| 24       | `db "frame %d begins %lld bytes below "`                  | It writes text into memory. `db` means 1 byte for each letter. |
| 25       | `db "the first one", 10, 0`                               | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 31       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 41       | `Show_Chain:`                                             | The function `Show_Chain` begins here. What it does: Goes from its own frame back to the first one. |
| 42       | `.Show_Chain_Push_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Chain_Push_Registers`. |
| 43       | `push rbp`                                                | It puts the number in `rbp` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 44       | `mov rbp, rsp`                                            | It copies the number in `rsp` into `rbp`. `rsp` keeps its number, the old number in `rbp` is gone. No flag changes. |
| 45       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 46       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `mov rbx, rbp`                                            | It copies the number in `rbp` into `rbx`. `rbp` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 48       | `mov r13d, 3`                                             | It puts the number 3 into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 49       | `.Show_Chain_Next:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Chain_Next`. |
| 50       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 51       | `mov rdx, r12`                                            | It copies the number in `r12` into `rdx`. `r12` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 52       | `sub rdx, rbx`                                            | It subtracts the number in `rbx` from `rdx` (8 bytes). The difference stays in `rdx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 53       | `mov esi, r13d`                                           | It copies the number in `r13d` into `esi`. `r13d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 54       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 55       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 56       | `mov rbx, [rbx]`                                          | It goes to the memory at the address in `rbx`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 57       | `dec r13d`                                                | It subtracts 1 from `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 58       | `jnz .Show_Chain_Next`                                    | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Show_Chain_Next`. If no, it simply goes on with the next line. |
| 59       | `.Show_Chain_Pop_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Chain_Pop_Registers`. |
| 60       | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 61       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 62       | `pop rbp`                                                 | It takes the top number from the stack and puts it into `rbp`, then `rsp` becomes 8 larger. No flag changes. |
| 63       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 73       | `Middle:`                                                 | The function `Middle` begins here. What it does: Only makes a frame with 32 bytes and calls on. |
| 74       | `.Middle_Push_Registers:`                                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Middle_Push_Registers`. |
| 75       | `push rbp`                                                | It puts the number in `rbp` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 76       | `mov rbp, rsp`                                            | It copies the number in `rsp` into `rbp`. `rsp` keeps its number, the old number in `rbp` is gone. No flag changes. |
| 77       | `sub rsp, 32`                                             | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 78       | `.Middle_Call:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Middle_Call`. |
| 79       | `call Show_Chain`                                         | It calls the function `Show_Chain`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Chain`. When `Show_Chain` is done, its `ret` comes back to the next line. What `Show_Chain` does: Goes from its own frame back to the first one. |
| 80       | `.Middle_Pop_Registers:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Middle_Pop_Registers`. |
| 81       | `leave`                                                   | It takes the frame down: `rsp` gets the number in `rbp`, and then the old `rbp` comes back from the stack. |
| 82       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 92       | `main:`                                                   | The function `main` begins here. What it does: Makes the first frame. |
| 93       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 94       | `push rbp`                                                | It puts the number in `rbp` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 95       | `mov rbp, rsp`                                            | It copies the number in `rsp` into `rbp`. `rsp` keeps its number, the old number in `rbp` is gone. No flag changes. |
| 96       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 97       | `sub rsp, 40`                                             | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 98       | `mov r12, rbp`                                            | It copies the number in `rbp` into `r12`. `rbp` keeps its number, the old number in `r12` is gone. No flag changes. |
| 99       | `.main_Call:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Call`. |
| 100      | `call Middle`                                             | It calls the function `Middle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Middle`. When `Middle` is done, its `ret` comes back to the next line. What `Middle` does: Only makes a frame with 32 bytes and calls on. |
| 101      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 102      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 103      | `add rsp, 40`                                             | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 104      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 105      | `pop rbp`                                                 | It takes the top number from the stack and puts it into `rbp`, then `rsp` becomes 8 larger. No flag changes. |
| 106      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 112      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `chain` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK036
$ nasm -f elf64 chain.asm
$ gcc chain.o -o chain
$ gdb -q ./chain
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555183 in main ()
(gdb) x/i $rip
=> 0x555555555183 <main>:    push   rbp
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 36 chain
```

#### Step 1 of 54, line 94: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x555555555183 <main>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffea70    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555183
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0x7fffffffea70` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555183` and is now `0x555555555184`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `70 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffea70`.

#### Step 2 of 54, line 95: `mov rbp, rsp`

*the frame begins here*

```text
(gdb) x/i $rip
=> 0x555555555184 <main+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555187     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffea70    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555183
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is `0x7fffffffe9c0`. Before, `rbp` held `0x7fffffffea70`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7fffffffea70` and is now `0x7fffffffe9c0`. `rip` was `0x555555555184` and is now `0x555555555187`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 54, line 96: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555187 <main+4>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555189     <main+6>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x00007fffffffea70
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555183    0x00007fffffffea30
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c0` becomes `0x7fffffffe9b8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555187` and is now `0x555555555189`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 4 of 54, line 97: `sub rsp, 40`

*make room, 48 bytes with r12*

```text
(gdb) x/i $rip
=> 0x555555555189 <main+6>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555518d     <main+10>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x00007fffffffea70    0x00007ffff7c2a601
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 40 = 0x7fffffffe990 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe990`. `rip` was `0x555555555189` and is now `0x55555555518d`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 54, line 98: `mov r12, rbp`

*keep the first frame*

```text
(gdb) x/i $rip
=> 0x55555555518d <main+10>:    mov    r12,rbp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960      * r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555190     <main.main_Call>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x00007fffffffea70    0x00007ffff7c2a601
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbp` into `r12`. The number is `0x7fffffffe9c0`. Before, `r12` held `0x7fffffffeaf8`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x7fffffffe9c0`. `rip` was `0x55555555518d` and is now `0x555555555190`. The instruction is 3 bytes long (`49 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 54, line 100: `call Middle`

*go one step deeper*

```text
(gdb) x/i $rip
=> 0x555555555190 <main.main_Call>:    call   0x555555555174 <Middle.Middle_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555174     <Middle.Middle_Push…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555195    0x0000000000000000
0x7fffffffe998:    0x0000000000000000    0x0000000000000000
0x7fffffffe9a8:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b8:    0x00007fffffffeaf8    0x00007fffffffea70
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555195`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Middle`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x555555555190` and is now `0x555555555174`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `95 51 55 55 55 55 00 00`. As a number that is `0x555555555195`.

#### Step 7 of 54, line 75: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x555555555174 <Middle.Middle_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe980     0x7fffffffe980       * rip    0x555555555175     <Middle.Middle_Push…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe980:    0x00007fffffffe9c0    0x0000555555555195
0x7fffffffe990:    0x0000000000000000    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe988` becomes `0x7fffffffe980`. Then the number `0x7fffffffe9c0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe980`. `rip` was `0x555555555174` and is now `0x555555555175`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe980`, holds `c0 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe9c0`.

#### Step 8 of 54, line 76: `mov rbp, rsp`

*the frame begins here*

```text
(gdb) x/i $rip
=> 0x555555555175 <Middle.Middle_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe980     0x7fffffffe980       * rip    0x555555555178     <Middle.Middle_Push…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe980:    0x00007fffffffe9c0    0x0000555555555195
0x7fffffffe990:    0x0000000000000000    0x0000000000000000
0x7fffffffe9a0:    0x0000000000000000    0x0000000000000000
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is `0x7fffffffe980`. Before, `rbp` held `0x7fffffffe9c0`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7fffffffe9c0` and is now `0x7fffffffe980`. `rip` was `0x555555555175` and is now `0x555555555178`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 54, line 77: `sub rsp, 32`

*make room*

```text
(gdb) x/i $rip
=> 0x555555555178 <Middle.Middle_Push_Registers+4>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x55555555517c     <Middle.Middle_Call>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
0x7fffffffe980:    0x00007fffffffe9c0    0x0000555555555195
0x7fffffffe990:    0x0000000000000000    0x0000000000000000
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe980`. The processor calculates 0x7fffffffe980 − 32 = 0x7fffffffe960 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe980` and is now `0x7fffffffe960`. `rip` was `0x555555555178` and is now `0x55555555517c`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 10 of 54, line 79: `call Show_Chain`

*show all frames*

```text
(gdb) x/i $rip
=> 0x55555555517c <Middle.Middle_Call>:    call   0x555555555140 <Show_Chain.Show_Chain_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe958     0x7fffffffe958       * rip    0x555555555140     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x0000555555555181    0x0000000001a00000
0x7fffffffe968:    0x0000000001a00000    0x0000000000008000
0x7fffffffe978:    0x00007fffffffe9a8    0x00007fffffffe9c0
0x7fffffffe988:    0x0000555555555195    0x0000000000000000
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555181`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Chain`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe960` and is now `0x7fffffffe958`. `rip` was `0x55555555517c` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe958`, holds `81 51 55 55 55 55 00 00`. As a number that is `0x555555555181`.

#### Step 11 of 54, line 43: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Show_Chain.Show_Chain_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555141     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
0x7fffffffe980:    0x00007fffffffe9c0    0x0000555555555195
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe958` becomes `0x7fffffffe950`. Then the number `0x7fffffffe980` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe958` and is now `0x7fffffffe950`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe950`, holds `80 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe980`.

#### Step 12 of 54, line 44: `mov rbp, rsp`

*the frame begins here*

```text
(gdb) x/i $rip
=> 0x555555555141 <Show_Chain.Show_Chain_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
* rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555144     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
0x7fffffffe980:    0x00007fffffffe9c0    0x0000555555555195
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is `0x7fffffffe950`. Before, `rbp` held `0x7fffffffe980`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7fffffffe980` and is now `0x7fffffffe950`. `rip` was `0x555555555141` and is now `0x555555555144`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 54, line 45: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555144 <Show_Chain.Show_Chain_Push_Registers+4>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe948     0x7fffffffe948       * rip    0x555555555145     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe948:    0x0000000000000000    0x00007fffffffe980
0x7fffffffe958:    0x0000555555555181    0x0000000001a00000
0x7fffffffe968:    0x0000000001a00000    0x0000000000008000
0x7fffffffe978:    0x00007fffffffe9a8    0x00007fffffffe9c0
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe950` becomes `0x7fffffffe948`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe950` and is now `0x7fffffffe948`. `rip` was `0x555555555144` and is now `0x555555555145`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe948`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 14 of 54, line 46: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555145 <Show_Chain.Show_Chain_Push_Registers+5>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555147     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe948` becomes `0x7fffffffe940`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe948` and is now `0x7fffffffe940`. `rip` was `0x555555555145` and is now `0x555555555147`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe940`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 15 of 54, line 47: `mov rbx, rbp`

*begin with this frame*

```text
(gdb) x/i $rip
=> 0x555555555147 <Show_Chain.Show_Chain_Push_Registers+7>:    mov    rbx,rbp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x7fffffffe950     140737488349520        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x55555555514a     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbp` into `rbx`. The number is `0x7fffffffe950`. Before, `rbx` held `0`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x7fffffffe950`. `rip` was `0x555555555147` and is now `0x55555555514a`. The instruction is 3 bytes long (`48 89 eb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 54, line 48: `mov r13d, 3`

*it is number 3*

```text
(gdb) x/i $rip
=> 0x55555555514a <Show_Chain.Show_Chain_Push_Registers+10>:    mov    r13d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe950     140737488349520        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944      * r13 0x3                3                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555150     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It puts the number `3` into `r13d`. That fills 4 bytes. Before, `r13d` held `1`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x3`. `rip` was `0x55555555514a` and is now `0x555555555150`. The instruction is 6 bytes long (`41 bd 03 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 54, line 50: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555150 <Show_Chain.Show_Chain_Next>:    lea    rdi,[rip+0x2eb9]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe950     140737488349520        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x3                3                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555157     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555150` and is now `0x555555555157`. The instruction is 7 bytes long (`48 8d 3d b9 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 54, line 51: `mov rdx, r12`

*load the first frame*

```text
(gdb) x/i $rip
=> 0x555555555157 <Show_Chain.Show_Chain_Next+7>:    mov    rdx,r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe950     140737488349520        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x7fffffffe9c0     140737488349632        r12 0x7fffffffe9c0     140737488349632        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x3                3                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x55555555515a     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x0000000000000000
0x7fffffffe950:    0x00007fffffffe980    0x0000555555555181
0x7fffffffe960:    0x0000000001a00000    0x0000000001a00000
0x7fffffffe970:    0x0000000000008000    0x00007fffffffe9a8
(gdb) x/48xb 0x555555558010
0x555555558010:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x555555558018:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x555555558020:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558028:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x555555558030:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x555555558038:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `r12` into `rdx`. The number is `0x7fffffffe9c0`. Before, `rdx` held `0x7fffffffeb08`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x7fffffffe9c0`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`4c 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 18 of the 54 steps of `chain`.** You find all of them in the extra book [26-frames.pdf](../textbook/steps/26-frames.pdf).

The other steps follow in [Week 37a](../WEEK037/WEEK037a.md).

---

## More Programs

The extra book [26-frames.pdf](../textbook/steps/26-frames.pdf) shows the steps of the other programs of this chapter, too: `broken` (8), `fixed` (8), `gaps` (10), `order` (8), `route` (22), `swap` (16), `trace` (8).

[Back to Week 36](WEEK036.md)
