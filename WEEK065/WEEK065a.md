# Week 65a: Every Line and Every Step in GDB

This is the second notebook of [Week 65](WEEK065.md), *Inside a Program File: The ELF Format and the Linker*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `header.asm`: the source code

```nasm
;
; FILE: header.asm
;
; DESCRIPTION:
; A program that looks at its own file.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

MOST                          equ 4096                          ; how much of the file we read

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Mode_Read:
  db        "rb", 0                                             ; read bytes
Path:
  db        "/proc/self/exe", 0                                 ; Linux: always this program
Text:
  db        "%02X %c%c%c, %d bits, machine %04X", 10, 0         ; line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Bytes:
  resb      MOST                                                ; the beginning of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads the beginning of its own file.
;
; @details The system knows where the file lies.
;
; @param   None
; @retval  eax  how many bytes were read
;
Load_Myself:
.Load_Myself_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rdi, [Path]                                         ; load address of the name
  lea       rsi, [Mode_Read]                                    ; load address of the way
  call      fopen wrt ..plt                                     ; open the file
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Bytes]                                        ; place 1: address in memory
  mov       esi, 1                                              ; place 2: bytes of one thing
  mov       edx, MOST                                           ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fread wrt ..plt                                     ; read the beginning
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
.Load_Myself_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the first signs of its own file.
;
; @details These bytes tell the system what kind of file it is.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  call      Load_Myself                                         ; read the file
  lea       rbx, [Bytes]                                        ; load address of the bytes
  movzx     esi, byte [rbx]                                     ; load the first byte
  movzx     edx, byte [rbx+1]                                   ; load the letter E
  movzx     ecx, byte [rbx+2]                                   ; load the letter L
  movzx     r8d, byte [rbx+3]                                   ; load the letter F
  movzx     r9d, byte [rbx+4]                                   ; 1 for 32 bits, 2 for 64 bits
  shl       r9d, 5                                              ; make 32 or 64 out of it
  movzx     eax, word [rbx+18]                                  ; load the kind of processor
  sub       rsp, 8                                              ; keep the stack aligned
  push      rax                                                 ; place 7 goes to the stack
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  add       rsp, 16                                             ; release place 7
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
| 14       | `extern fclose`                                           | `fclose` is not in this file. The linker finds it in a library. |
| 15       | `extern fopen`                                            | `fopen` is not in this file. The linker finds it in a library. |
| 16       | `extern fread`                                            | `fread` is not in this file. The linker finds it in a library. |
| 17       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 19       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `MOST equ 4096`                                           | It gives a number a name: `MOST` means `4096` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 28       | `Mode_Read:`                                              | A name for the memory that follows. In the code, `Mode_Read` is the address of its first byte, and `[Mode_Read]` is what lies there. |
| 29       | `db "rb", 0`                                              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 30       | `Path:`                                                   | A name for the memory that follows. In the code, `Path` is the address of its first byte, and `[Path]` is what lies there. |
| 31       | `db "/proc/self/exe", 0`                                  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 32       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 33       | `db "%02X %c%c%c, %d bits, machine %04X", 10, 0`          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 39       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 40       | `Bytes:`                                                  | A name for the memory that follows. In the code, `Bytes` is the address of its first byte, and `[Bytes]` is what lies there. |
| 41       | `resb MOST`                                               | It reserves room in memory: `MOST` times 1 byte. It is 0 when the program starts. |
| 47       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 57       | `Load_Myself:`                                            | The function `Load_Myself` begins here. What it does: Reads the beginning of its own file. |
| 58       | `.Load_Myself_Push_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Load_Myself_Push_Registers`. |
| 59       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 60       | `lea rdi, [Path]`                                         | It works out the address of `Path` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `lea rsi, [Mode_Read]`                                    | It works out the address of `Mode_Read` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `call fopen wrt ..plt`                                    | It calls the function `fopen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fopen`. When `fopen` is done, its `ret` comes back to the next line. What `fopen` does: opens a file. The words `wrt ..plt` let the linker find it in a library. |
| 63       | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 64       | `lea rdi, [Bytes]`                                        | It works out the address of `Bytes` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `mov esi, 1`                                              | It puts the number 1 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 66       | `mov edx, MOST`                                           | It puts the number `MOST` (that is 4096) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 67       | `mov rcx, rbx`                                            | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 68       | `call fread wrt ..plt`                                    | It calls the function `fread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fread`. When `fread` is done, its `ret` comes back to the next line. What `fread` does: reads bytes from a file. The words `wrt ..plt` let the linker find it in a library. |
| 69       | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 70       | `call fclose wrt ..plt`                                   | It calls the function `fclose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fclose`. When `fclose` is done, its `ret` comes back to the next line. What `fclose` does: closes a file. The words `wrt ..plt` let the linker find it in a library. |
| 71       | `.Load_Myself_Pop_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Load_Myself_Pop_Registers`. |
| 72       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 73       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 83       | `main:`                                                   | The function `main` begins here. What it does: Shows the first signs of its own file. |
| 84       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 85       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 86       | `call Load_Myself`                                        | It calls the function `Load_Myself`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Myself`. When `Load_Myself` is done, its `ret` comes back to the next line. What `Load_Myself` does: Reads the beginning of its own file. |
| 87       | `lea rbx, [Bytes]`                                        | It works out the address of `Bytes` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 88       | `movzx esi, byte [rbx]`                                   | It copies the number in memory at the address in `rbx` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 89       | `movzx edx, byte [rbx+1]`                                 | It copies the number in memory at the address in `rbx` plus 1 (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 90       | `movzx ecx, byte [rbx+2]`                                 | It copies the number in memory at the address in `rbx` plus 2 (1 byte) into the larger register `ecx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 91       | `movzx r8d, byte [rbx+3]`                                 | It copies the number in memory at the address in `rbx` plus 3 (1 byte) into the larger register `r8d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 92       | `movzx r9d, byte [rbx+4]`                                 | It copies the number in memory at the address in `rbx` plus 4 (1 byte) into the larger register `r9d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 93       | `shl r9d, 5`                                              | It moves all bits of `r9d` 5 places to the left. Zeros come in at the right. That is the same as multiplying by 32. Writing to `r9d` sets the upper half of `r9` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 94       | `movzx eax, word [rbx+18]`                                | It copies the number in memory at the address in `rbx` plus 18 (2 bytes) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 95       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 96       | `push rax`                                                | It puts the number in `rax` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 97       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 98       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 99       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 100      | `add rsp, 16`                                             | It adds 16 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 101      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 102      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 103      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 104      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 110      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `header` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK065
$ nasm -f elf64 header.asm
$ gcc header.o -o header
$ gdb -q ./header
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00005555555551aa in main ()
(gdb) x/i $rip
=> 0x5555555551aa <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 65 header
```

#### Step 1 of 33, line 85: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551aa <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x5555555551aa` and is now `0x5555555551ab`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 33, line 86: `call Load_Myself`

*read the file*

```text
(gdb) x/i $rip
=> 0x5555555551ab <main+1>:    call   0x555555555170 <Load_Myself.Load_Myself_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555170     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551aa    0x00007fffffffea20
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551b0`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Load_Myself`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551ab` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `b0 51 55 55 55 55 00 00`. As a number that is `0x5555555551b0`.

#### Step 3 of 33, line 59: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555170 <Load_Myself.Load_Myself_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555171     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555170` and is now `0x555555555171`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 4 of 33, line 60: `lea rdi, [Path]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555555171 <Load_Myself.Load_Myself_Push_Registers+1>:    lea    rdi,[rip+0x2e9b]        # 0x555555558013
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555178     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558013` goes into `rdi`. This is the address of `Path`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558013`. `rip` was `0x555555555171` and is now `0x555555555178`. The instruction is 7 bytes long (`48 8d 3d 9b 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 33, line 61: `lea rsi, [Mode_Read]`

*load address of the way*

```text
(gdb) x/i $rip
=> 0x555555555178 <Load_Myself.Load_Myself_Push_Registers+8>:    lea    rsi,[rip+0x2e91]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517f     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rsi`. This is the address of `Mode_Read`.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x555555558010`. `rip` was `0x555555555178` and is now `0x55555555517f`. The instruction is 7 bytes long (`48 8d 35 91 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 33, line 62: `call fopen wrt ..plt`

*open the file*

```text
(gdb) x/i $rip
=> 0x55555555517f <Load_Myself.Load_Myself_Push_Registers+15>:    call   0x555555555060 <fopen@plt>
(gdb) nexti
(gdb) info registers
* rax 0x55555555a010     93824992256016       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x3                3                    * r11 0x202              514                    ds     0x0                0
* rdx 0x8                8                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555184     <Load_Myself.Load_M…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `fopen wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x55555555a010`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x55555555a010`. `rcx` was `0x555555557da8` and is now `0x3`. `rdx` was `0x7fffffffeaf8` and is now `0x8`. `rsi` was `0x555555558010` and is now `0x2c`. `rdi` was `0x555555558013` and is now `0x555555558012`. `r8` was `0x7ffff7e12680` and is now `0x0`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r11` was `0x203` and is now `0x202`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 dc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 33, line 63: `mov rbx, rax`

*keep the file*

```text
(gdb) x/i $rip
=> 0x555555555184 <Load_Myself.Load_Myself_Push_Registers+20>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x55555555a010     93824992256016         r9  0x0                0                      cs     0x33               51
* rbx 0x55555555a010     93824992256016         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555187     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x55555555a010`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x55555555a010`. `rip` was `0x555555555184` and is now `0x555555555187`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 33, line 64: `lea rdi, [Bytes]`

*place 1: address in memory*

```text
(gdb) x/i $rip
=> 0x555555555187 <Load_Myself.Load_Myself_Push_Registers+23>:    lea    rdi,[rip+0x2ebe]        # 0x55555555804c
(gdb) stepi
(gdb) info registers
  rax 0x55555555a010     93824992256016         r9  0x0                0                      cs     0x33               51
  rbx 0x55555555a010     93824992256016         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
* rdi 0x55555555804c     93824992247884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518e     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555804c` goes into `rdi`. This is the address of `Text+42`.
- **Registers:**  `rdi` was `0x555555558012` and is now `0x55555555804c`. `rip` was `0x555555555187` and is now `0x55555555518e`. The instruction is 7 bytes long (`48 8d 3d be 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 33, line 65: `mov esi, 1`

*place 2: bytes of one thing*

```text
(gdb) x/i $rip
=> 0x55555555518e <Load_Myself.Load_Myself_Push_Registers+30>:    mov    esi,0x1
(gdb) stepi
(gdb) info registers
  rax 0x55555555a010     93824992256016         r9  0x0                0                      cs     0x33               51
  rbx 0x55555555a010     93824992256016         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555804c     93824992247884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555193     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It puts the number `1` into `esi`. That fills 4 bytes. Before, `esi` held 44 (in hex `0x2c`). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2c` and is now `0x1`. `rip` was `0x55555555518e` and is now `0x555555555193`. The instruction is 5 bytes long (`be 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 33, line 66: `mov edx, MOST`

*place 3: how many things*

```text
(gdb) x/i $rip
=> 0x555555555193 <Load_Myself.Load_Myself_Push_Registers+35>:    mov    edx,0x1000
(gdb) stepi
(gdb) info registers
  rax 0x55555555a010     93824992256016         r9  0x0                0                      cs     0x33               51
  rbx 0x55555555a010     93824992256016         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
* rdx 0x1000             4096                   r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555804c     93824992247884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555198     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `edx`. That fills 4 bytes. Before, `edx` held `8`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x8` and is now `0x1000`. `rip` was `0x555555555193` and is now `0x555555555198`. The instruction is 5 bytes long (`ba 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 33, line 67: `mov rcx, rbx`

*place 4: the file*

```text
(gdb) x/i $rip
=> 0x555555555198 <Load_Myself.Load_Myself_Push_Registers+40>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x55555555a010     93824992256016         r9  0x0                0                      cs     0x33               51
  rbx 0x55555555a010     93824992256016         r10 0x0                0                      ss     0x2b               43
* rcx 0x55555555a010     93824992256016         r11 0x202              514                    ds     0x0                0
  rdx 0x1000             4096                   r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555804c     93824992247884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519b     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is `0x55555555a010`. Before, `rcx` held `3`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x3` and is now `0x55555555a010`. `rip` was `0x555555555198` and is now `0x55555555519b`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 33, line 68: `call fread wrt ..plt`

*read the beginning*

```text
(gdb) x/i $rip
=> 0x55555555519b <Load_Myself.Load_Myself_Push_Registers+43>:    call   0x555555555030 <fread@plt>
(gdb) nexti
(gdb) info registers
* rax 0x1000             4096                   r9  0x0                0                      cs     0x33               51
  rbx 0x55555555a010     93824992256016         r10 0x0                0                      ss     0x2b               43
* rcx 0x55555555a0f0     93824992256240         r11 0x202              514                    ds     0x0                0
* rdx 0x55555555a0f0     93824992256240         r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x55555555804c     93824992247884         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a0     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `fread wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 4096 (in hex `0x1000`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x55555555a010` and is now `0x1000`. `rcx` was `0x55555555a010` and is now `0x55555555a0f0`. `rdx` was `0x1000` and is now `0x55555555a0f0`. `rsi` was `0x1` and is now `0x55555555804c`. `rdi` was `0x55555555804c` and is now `0x3`. `rip` was `0x55555555519b` and is now `0x5555555551a0`. The instruction is 5 bytes long (`e8 90 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 33, line 69: `mov rdi, rbx`

*load the file*

```text
(gdb) x/i $rip
=> 0x5555555551a0 <Load_Myself.Load_Myself_Push_Registers+48>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1000             4096                   r9  0x0                0                      cs     0x33               51
  rbx 0x55555555a010     93824992256016         r10 0x0                0                      ss     0x2b               43
  rcx 0x55555555a0f0     93824992256240         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a0f0     93824992256240         r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555804c     93824992247884         r13 0x1                1                      fs     0x0                0
* rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a3     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x55555555a010`. Before, `rdi` held `3`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x3` and is now `0x55555555a010`. `rip` was `0x5555555551a0` and is now `0x5555555551a3`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 33, line 70: `call fclose wrt ..plt`

*close it*

```text
(gdb) x/i $rip
=> 0x5555555551a3 <Load_Myself.Load_Myself_Push_Registers+51>:    call   0x555555555040 <fclose@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551a8
(gdb) continue
(gdb) info registers
* rax 0x0                0                    * r9  0x4533cb8b642d9b99 4986553011970874265    cs     0x33               51
  rbx 0x55555555a010     93824992256016       * r10 0x1e1              481                    ss     0x2b               43
* rcx 0x55555555a        22906492250          * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x55555555a1f0     93824992256496         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a8     <Load_Myself.Load_M…   gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `fclose wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1000` and is now `0x0`. `rcx` was `0x55555555a0f0` and is now `0x55555555a`. `rdx` was `0x55555555a0f0` and is now `0xf`. `rsi` was `0x55555555804c` and is now `0x55555555a1f0`. `r8` was `0x0` and is now `0x1e0`. `r9` was `0x0` and is now `0x4533cb8b642d9b99`. `r10` was `0x0` and is now `0x1e1`. `r11` was `0x202` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551a3` and is now `0x5555555551a8`. The instruction is 5 bytes long (`e8 98 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 33, line 72: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Load_Myself.Load_Myself_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4533cb8b642d9b99 4986553011970874265    cs     0x33               51
* rbx 0x0                0                      r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555555a        22906492250            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555a1f0     93824992256496         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551a9     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551aa    0x00007fffffffea20
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rbx` was `0x55555555a010` and is now `0x0`. `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551a8` and is now `0x5555555551a9`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 16 of 33, line 73: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551a9 <Load_Myself.Load_Myself_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4533cb8b642d9b99 4986553011970874265    cs     0x33               51
  rbx 0x0                0                      r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555555a        22906492250            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555a1f0     93824992256496         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b0     <main+6>            gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551b0`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x5555555551a9` and is now `0x5555555551b0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `b0 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 17 of 33, line 87: `lea rbx, [Bytes]`

*load address of the bytes*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <main+6>:    lea    rbx,[rip+0x2e95]        # 0x55555555804c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4533cb8b642d9b99 4986553011970874265    cs     0x33               51
* rbx 0x55555555804c     93824992247884         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555555a        22906492250            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555a1f0     93824992256496         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b7     <main+13>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555804c` goes into `rbx`. This is the address of `Text+42`.
- **Registers:**  `rbx` was `0x0` and is now `0x55555555804c`. `rip` was `0x5555555551b0` and is now `0x5555555551b7`. The instruction is 7 bytes long (`48 8d 1d 95 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 33, line 88: `movzx esi, byte [rbx]`

*load the first byte*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <main+13>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x55555555804c
0x55555555804c:    0x7f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4533cb8b642d9b99 4986553011970874265    cs     0x33               51
  rbx 0x55555555804c     93824992247884         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555555a        22906492250            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7f               127                    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ba     <main+16>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/1xb 0x55555555804c
0x55555555804c:    0x7f
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x55555555804c`. That is the address: `0x55555555804c`. That is the place that we call `Text+42`. It takes the small number 127 (in hex `0x7f`) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 127 (in hex `0x7f`).
- **Registers:**  `rsi` was `0x55555555a1f0` and is now `0x7f`. `rip` was `0x5555555551b7` and is now `0x5555555551ba`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555804c` (`Text+42`): `7f`. The lowest byte stands first. Reading does not change them.

#### Step 19 of 33, line 89: `movzx edx, byte [rbx+1]`

*load the letter E*

```text
(gdb) x/i $rip
=> 0x5555555551ba <main+16>:    movzx  edx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x55555555804d
0x55555555804d:    0x45
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4533cb8b642d9b99 4986553011970874265    cs     0x33               51
  rbx 0x55555555804c     93824992247884         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555555a        22906492250            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x45               69                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7f               127                    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551be     <main+20>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/1xb 0x55555555804d
0x55555555804d:    0x45
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x55555555804c`. It calculates `rbx+0x1` and gets `0x55555555804d`. That is the place that we call `Text+43`. It takes the small number 69 (in hex `0x45`) from the memory at `[rbx+1]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 69 (in hex `0x45`).
- **Registers:**  `rdx` was `0xf` and is now `0x45`. `rip` was `0x5555555551ba` and is now `0x5555555551be`. The instruction is 4 bytes long (`0f b6 53 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555804d` (`Text+43`): `45`. The lowest byte stands first. Reading does not change them.

#### Step 20 of 33, line 90: `movzx ecx, byte [rbx+2]`

*load the letter L*

```text
(gdb) x/i $rip
=> 0x5555555551be <main+20>:    movzx  ecx,BYTE PTR [rbx+0x2]
(gdb) x/1xb 0x55555555804e
0x55555555804e:    0x4c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4533cb8b642d9b99 4986553011970874265    cs     0x33               51
  rbx 0x55555555804c     93824992247884         r10 0x1e1              481                    ss     0x2b               43
* rcx 0x4c               76                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x45               69                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7f               127                    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c2     <main+24>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/1xb 0x55555555804e
0x55555555804e:    0x4c
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x55555555804c`. It calculates `rbx+0x2` and gets `0x55555555804e`. That is the place that we call `Text+44`. It takes the small number 76 (in hex `0x4c`) from the memory at `[rbx+2]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is 76 (in hex `0x4c`).
- **Registers:**  `rcx` was `0x55555555a` and is now `0x4c`. `rip` was `0x5555555551be` and is now `0x5555555551c2`. The instruction is 4 bytes long (`0f b6 4b 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555804e` (`Text+44`): `4c`. The lowest byte stands first. Reading does not change them.

#### Step 21 of 33, line 91: `movzx r8d, byte [rbx+3]`

*load the letter F*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <main+24>:    movzx  r8d,BYTE PTR [rbx+0x3]
(gdb) x/1xb 0x55555555804f
0x55555555804f:    0x46
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4533cb8b642d9b99 4986553011970874265    cs     0x33               51
  rbx 0x55555555804c     93824992247884         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x4c               76                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x45               69                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7f               127                    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c7     <main+29>           gs_base 0x0                0
* r8  0x46               70                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/1xb 0x55555555804f
0x55555555804f:    0x46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x55555555804c`. It calculates `rbx+0x3` and gets `0x55555555804f`. That is the place that we call `Text+45`. It takes the small number 70 (in hex `0x46`) from the memory at `[rbx+3]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is 70 (in hex `0x46`).
- **Registers:**  `r8` was `0x1e0` and is now `0x46`. `rip` was `0x5555555551c2` and is now `0x5555555551c7`. The instruction is 5 bytes long (`44 0f b6 43 03`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555804f` (`Text+45`): `46`. The lowest byte stands first. Reading does not change them.

#### Step 22 of 33, line 92: `movzx r9d, byte [rbx+4]`

*1 for 32 bits, 2 for 64 bits*

```text
(gdb) x/i $rip
=> 0x5555555551c7 <main+29>:    movzx  r9d,BYTE PTR [rbx+0x4]
(gdb) x/1xb 0x555555558050
0x555555558050:    0x02
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r9  0x2                2                      cs     0x33               51
  rbx 0x55555555804c     93824992247884         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x4c               76                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x45               69                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7f               127                    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551cc     <main+34>           gs_base 0x0                0
  r8  0x46               70                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558050
0x555555558050:    0x02
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x55555555804c`. It calculates `rbx+0x4` and gets `0x555555558050`. That is the place that we call `Text+46`. It takes the small number `2` from the memory at `[rbx+4]` (1 byte) and puts it into the larger `r9d` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `r9` was `0x4533cb8b642d9b99` and is now `0x2`. `rip` was `0x5555555551c7` and is now `0x5555555551cc`. The instruction is 5 bytes long (`44 0f b6 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558050` (`Text+46`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 23 of 33, line 93: `shl r9d, 5`

*make 32 or 64 out of it*

```text
(gdb) x/i $rip
=> 0x5555555551cc <main+34>:    shl    r9d,0x5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r9  0x40               64                     cs     0x33               51
  rbx 0x55555555804c     93824992247884         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x4c               76                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x45               69                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7f               127                    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551d0     <main+38>           gs_base 0x0                0
  r8  0x46               70                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It moves all bits of `r9d` 5 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0010 before = 20000 0000 0000 0000 0000 0000 0100 0000 after = 64`
- **Registers:**  `r9` was `0x2` and is now `0x40`. `rip` was `0x5555555551cc` and is now `0x5555555551d0`. The instruction is 4 bytes long (`41 c1 e1 05`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 33, line 94: `movzx eax, word [rbx+18]`

*load the kind of processor*

```text
(gdb) x/i $rip
=> 0x5555555551d0 <main+38>:    movzx  eax,WORD PTR [rbx+0x12]
(gdb) x/2xb 0x55555555805e
0x55555555805e:    0x3e    0x00
(gdb) stepi
(gdb) info registers
* rax 0x3e               62                     r9  0x40               64                     cs     0x33               51
  rbx 0x55555555804c     93824992247884         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x4c               76                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x45               69                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7f               127                    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551d4     <main+42>           gs_base 0x0                0
  r8  0x46               70                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/2xb 0x55555555805e
0x55555555805e:    0x3e    0x00
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x55555555804c`. It calculates `rbx+0x12` and gets `0x55555555805e`. That is the place that we call `Text+60`. It takes the small number 62 (in hex `0x3e`) from the memory at `[rbx+18]` (2 bytes) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 62 (in hex `0x3e`).
- **Registers:**  `rax` was `0x0` and is now `0x3e`. `rip` was `0x5555555551d0` and is now `0x5555555551d4`. The instruction is 4 bytes long (`0f b7 43 12`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555805e` (`Text+60`): `3e 00`. The lowest byte stands first. Reading does not change them. As a number that is 62 (in hex `0x3e`).

#### Step 25 of 33, line 95: `sub rsp, 8`

*keep the stack aligned*

```text
(gdb) x/i $rip
=> 0x5555555551d4 <main+42>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3e               62                     r9  0x40               64                     cs     0x33               51
  rbx 0x55555555804c     93824992247884         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x4c               76                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x45               69                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7f               127                    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551d8     <main+46>           gs_base 0x0                0
  r8  0x46               70                   * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551b0    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551aa    0x00007fffffffea20
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 − 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551d4` and is now `0x5555555551d8`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 26 of 33, line 96: `push rax`

*place 7 goes to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <main+46>:    push   rax
(gdb) stepi
(gdb) info registers
  rax 0x3e               62                     r9  0x40               64                     cs     0x33               51
  rbx 0x55555555804c     93824992247884         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x4c               76                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x45               69                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7f               127                    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d9     <main+47>           gs_base 0x0                0
  r8  0x46               70                     eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x000000000000003e    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number 62 (in hex `0x3e`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x5555555551d8` and is now `0x5555555551d9`. The instruction is 1 byte long (`50`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `3e 00 00 00 00 00 00 00`. As a number that is 62 (in hex `0x3e`).

#### Step 27 of 33, line 97: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551d9 <main+47>:    lea    rdi,[rip+0x2e42]        # 0x555555558022
(gdb) stepi
(gdb) info registers
  rax 0x3e               62                     r9  0x40               64                     cs     0x33               51
  rbx 0x55555555804c     93824992247884         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x4c               76                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x45               69                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7f               127                    r13 0x1                1                      fs     0x0                0
* rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e0     <main+54>           gs_base 0x0                0
  r8  0x46               70                     eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x000000000000003e    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558022` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x55555555a010` and is now `0x555555558022`. `rip` was `0x5555555551d9` and is now `0x5555555551e0`. The instruction is 7 bytes long (`48 8d 3d 42 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 33, line 98: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551e0 <main+54>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x40               64                     cs     0x33               51
  rbx 0x55555555804c     93824992247884         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x4c               76                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x45               69                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7f               127                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e2     <main+56>           gs_base 0x0                0
  r8  0x46               70                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x000000000000003e    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 62 (in hex `0x3e`).
- **Registers:**  `rax` was `0x3e` and is now `0x0`. `rip` was `0x5555555551e0` and is now `0x5555555551e2`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 33, line 99: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551e2 <main+56>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x1e               30                   * r9  0x0                0                      cs     0x33               51
  rbx 0x55555555804c     93824992247884       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e7     <main+61>           gs_base 0x0                0
* r8  0x1e               30                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x000000000000003e    0x00005555555551b0
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 30 (in hex `0x1e`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1e`. `rcx` was `0x4c` and is now `0x0`. `rdx` was `0x45` and is now `0x0`. `rsi` was `0x7f` and is now `0x7fffffffe7f0`. `rdi` was `0x555555558022` and is now `0x7fffffffe7c0`. `r8` was `0x46` and is now `0x1e`. `r9` was `0x40` and is now `0x0`. `r10` was `0x1e1` and is now `0x1010`. `rip` was `0x5555555551e2` and is now `0x5555555551e7`. The instruction is 5 bytes long (`e8 69 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 33, line 100: `add rsp, 16`

*release place 7*

```text
(gdb) x/i $rip
=> 0x5555555551e7 <main+61>:    add    rsp,0x10
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555555804c     93824992247884         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551eb     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1e               30                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 16 = 0x7fffffffe9b0 and puts the result into `rsp`. It gives 16 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9b0`. `rip` was `0x5555555551e7` and is now `0x5555555551eb`. The instruction is 4 bytes long (`48 83 c4 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 31 of 33, line 102: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551eb <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555804c     93824992247884         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ed     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1e               30                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 30 (in hex `0x1e`).
- **Registers:**  `rax` was `0x1e` and is now `0x0`. `rip` was `0x5555555551eb` and is now `0x5555555551ed`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 33, line 103: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ed <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551ee     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551aa    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x55555555804c` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551ed` and is now `0x5555555551ee`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 33 of 33, line 104: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551ee <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0x8f95df6ff271e131
(gdb) x/54xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x25    0x30    0x32    0x58    0x20    0x25
0x555555558028:    0x63    0x25    0x63    0x25    0x63    0x2c    0x20    0x25
0x555555558030:    0x64    0x20    0x62    0x69    0x74    0x73    0x2c    0x20
0x555555558038:    0x6d    0x61    0x63    0x68    0x69    0x6e    0x65    0x20
0x555555558040:    0x25    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551ee` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `myself.asm`: the source code

```nasm
;
; FILE: myself.asm
;
; DESCRIPTION:
; Shows the machine code of one of its functions.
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
  db        "%02X ", 0                                          ; one byte

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies a number by 3.
;
; @details It is never called. We only read it.
;
; @param   edi  the number
; @retval  eax  three times the number
;
Triple:
.Triple_Calculate:
  lea       eax, [rdi+rdi*2]                                    ; one time and two times
  ret                                                           ; return to caller
Triple_End:

;
; @brief   Reads code as if it were data.
;
; @details Reading is allowed in .text, writing is not.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  xor       ebx, ebx                                            ; begin with byte 0
.main_Next:
  lea       rax, [Triple]                                       ; load address of the function
  lea       rdi, [Form]                                         ; load address of the line
  movzx     esi, byte [rax+rbx]                                 ; load one byte of code
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       ebx                                                 ; go to the next byte
  cmp       ebx, Triple_End-Triple                              ; compare with its size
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
| 24       | `Form:`                                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 25       | `db "%02X ", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 41       | `Triple:`                                                 | The function `Triple` begins here. What it does: Multiplies a number by 3. |
| 42       | `.Triple_Calculate:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Triple_Calculate`. |
| 43       | `lea eax, [rdi+rdi*2]`                                    | It works out the address in `rdi` plus `rdi` times 2 and puts this address into `eax`. It only calculates: it does not read the memory. No flag changes. |
| 44       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 45       | `Triple_End:`                                             | The function `Triple_End` begins here.                       |
| 55       | `main:`                                                   | The function `main` begins here. What it does: Reads code as if it were data. |
| 56       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 57       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 59       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 60       | `lea rax, [Triple]`                                       | It works out the address of `Triple` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `movzx esi, byte [rax+rbx]`                               | It copies the number in memory at the address in `rax` plus `rbx` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 63       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 64       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 65       | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 66       | `cmp ebx, Triple_End-Triple`                              | It compares the number in `ebx` (4 bytes) with the number `Triple_End-Triple`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 67       | `jl .main_Next`                                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 68       | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 69       | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 70       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 71       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 72       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 73       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 79       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `myself` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK065
$ nasm -f elf64 myself.asm
$ gcc myself.o -o myself
$ gdb -q ./myself
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555154 in main ()
(gdb) x/i $rip
=> 0x555555555154 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 65 myself
```

#### Step 1 of 39, line 57: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555154 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555155     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe918` becomes `0x7fffffffe910`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe918` and is now `0x7fffffffe910`. `rip` was `0x555555555154` and is now `0x555555555155`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe910`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 39, line 58: `xor ebx, ebx`

*begin with byte 0*

```text
(gdb) x/i $rip
=> 0x555555555155 <main+1>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555157     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 39, line 60: `lea rax, [Triple]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Next>:    lea    rax,[rip+0xfffffffffffffff2]        # 0x555555555150 <Triple.Triple_Calculate>
(gdb) stepi
(gdb) info registers
* rax 0x555555555150     93824992235856         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555515e     <main.main_Next+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555150` goes into `rax`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555555150`. `rip` was `0x555555555157` and is now `0x55555555515e`. The instruction is 7 bytes long (`48 8d 05 f2 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 39, line 61: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Next+7>:    lea    rdi,[rip+0x2eab]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x555555555150     93824992235856         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555165     <main.main_Next+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x55555555515e` and is now `0x555555555165`. The instruction is 7 bytes long (`48 8d 3d ab 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 39, line 62: `movzx esi, byte [rax+rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555555150
0x555555555150 <Triple.Triple_Calculate>:    0x8d
(gdb) stepi
(gdb) info registers
  rax 0x555555555150     93824992235856         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
* rsi 0x8d               141                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555169     <main.main_Next+18>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555555150
0x555555555150 <Triple.Triple_Calculate>:    0x8d
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555555150` and `rbx` holds `0`. It calculates `rax+rbx` and gets `0x555555555150`. It takes the small number `0x8d` (with a sign that is -115) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 141 (in hex `0x8d`).
- **Registers:**  `rsi` was `0x7fffffffea48` and is now `0x8d`. `rip` was `0x555555555165` and is now `0x555555555169`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555555150`: `8d`. The lowest byte stands first. Reading does not change them.

#### Step 6 of 39, line 63: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x8d               141                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555516b     <main.main_Next+20>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55555150`.
- **Registers:**  `rax` was `0x555555555150` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 39, line 64: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
* rsi 0x7fffffffe760     140737488349024        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555170     <main.main_Next+25>   gs_base 0x0                0
* r8  0x3                3                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x555555557db8` and is now `0x0`. `rdx` was `0x7fffffffea58` and is now `0x0`. `rsi` was `0x8d` and is now `0x7fffffffe760`. `rdi` was `0x555555558010` and is now `0x7fffffffe730`. `r8` was `0x7ffff7e12680` and is now `0x3`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555516b` and is now `0x555555555170`. The instruction is 5 bytes long (`e8 d0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 39, line 65: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe760     140737488349024        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555172     <main.main_Next+27>   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 39, line 66: `cmp ebx, Triple_End-Triple`

*compare with its size*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+27>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe760     140737488349024        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555175     <main.main_Next+30>   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `4`. Secretly it subtracts: 1 − 4 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555172` and is now `0x555555555175`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 39, line 67: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555175 <main.main_Next+30>:    jl     0x555555555157 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe760     140737488349024        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555157     <main.main_Next>    gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555175` and is now `0x555555555157`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 39, line 60: `lea rax, [Triple]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Next>:    lea    rax,[rip+0xfffffffffffffff2]        # 0x555555555150 <Triple.Triple_Calculate>
(gdb) stepi
(gdb) info registers
* rax 0x555555555150     93824992235856         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe760     140737488349024        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555515e     <main.main_Next+7>   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555150` goes into `rax`.
- **Registers:**  `rax` was `0x3` and is now `0x555555555150`. `rip` was `0x555555555157` and is now `0x55555555515e`. The instruction is 7 bytes long (`48 8d 05 f2 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 39, line 61: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Next+7>:    lea    rdi,[rip+0x2eab]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x555555555150     93824992235856         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe760     140737488349024        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555165     <main.main_Next+14>   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe730` and is now `0x555555558010`. `rip` was `0x55555555515e` and is now `0x555555555165`. The instruction is 7 bytes long (`48 8d 3d ab 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 39, line 62: `movzx esi, byte [rax+rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555555151
0x555555555151 <Triple.Triple_Calculate+1>:    0x04
(gdb) stepi
(gdb) info registers
  rax 0x555555555150     93824992235856         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555169     <main.main_Next+18>   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555555151
0x555555555151 <Triple.Triple_Calculate+1>:    0x04
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555555150` and `rbx` holds `1`. It calculates `rax+rbx` and gets `0x555555555151`. It takes the small number `4` from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `4`.
- **Registers:**  `rsi` was `0x7fffffffe760` and is now `0x4`. `rip` was `0x555555555165` and is now `0x555555555169`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555555151`: `04`. The lowest byte stands first. Reading does not change them.

#### Step 14 of 39, line 63: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555516b     <main.main_Next+20>   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55555150`.
- **Registers:**  `rax` was `0x555555555150` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 39, line 64: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
* rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555170     <main.main_Next+25>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x4` and is now `0x7fffffffe761`. `rdi` was `0x555555558010` and is now `0x7fffffffe730`. `r8` was `0x3` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555516b` and is now `0x555555555170`. The instruction is 5 bytes long (`e8 d0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 39, line 65: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555172     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 39, line 66: `cmp ebx, Triple_End-Triple`

*compare with its size*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+27>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555175     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `4`. Secretly it subtracts: 2 − 4 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555172` and is now `0x555555555175`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 39, line 67: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555175 <main.main_Next+30>:    jl     0x555555555157 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555157     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555175` and is now `0x555555555157`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 39, line 60: `lea rax, [Triple]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Next>:    lea    rax,[rip+0xfffffffffffffff2]        # 0x555555555150 <Triple.Triple_Calculate>
(gdb) stepi
(gdb) info registers
* rax 0x555555555150     93824992235856         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555515e     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555150` goes into `rax`.
- **Registers:**  `rax` was `0x3` and is now `0x555555555150`. `rip` was `0x555555555157` and is now `0x55555555515e`. The instruction is 7 bytes long (`48 8d 05 f2 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 39, line 61: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Next+7>:    lea    rdi,[rip+0x2eab]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x555555555150     93824992235856         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555165     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe730` and is now `0x555555558010`. `rip` was `0x55555555515e` and is now `0x555555555165`. The instruction is 7 bytes long (`48 8d 3d ab 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 39, line 62: `movzx esi, byte [rax+rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555555152
0x555555555152 <Triple.Triple_Calculate+2>:    0x7f
(gdb) stepi
(gdb) info registers
  rax 0x555555555150     93824992235856         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
* rsi 0x7f               127                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555169     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555555152
0x555555555152 <Triple.Triple_Calculate+2>:    0x7f
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555555150` and `rbx` holds `2`. It calculates `rax+rbx` and gets `0x555555555152`. It takes the small number 127 (in hex `0x7f`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 127 (in hex `0x7f`).
- **Registers:**  `rsi` was `0x7fffffffe761` and is now `0x7f`. `rip` was `0x555555555165` and is now `0x555555555169`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555555152`: `7f`. The lowest byte stands first. Reading does not change them.

#### Step 22 of 39, line 63: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7f               127                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555516b     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55555150`.
- **Registers:**  `rax` was `0x555555555150` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 39, line 64: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
* rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555170     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x7f` and is now `0x7fffffffe761`. `rdi` was `0x555555558010` and is now `0x7fffffffe730`. `rip` was `0x55555555516b` and is now `0x555555555170`. The instruction is 5 bytes long (`e8 d0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 39, line 65: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555172     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 39, line 66: `cmp ebx, Triple_End-Triple`

*compare with its size*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+27>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555175     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `4`. Secretly it subtracts: 3 − 4 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555172` and is now `0x555555555175`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 39, line 67: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555175 <main.main_Next+30>:    jl     0x555555555157 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555157     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555175` and is now `0x555555555157`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 39, line 60: `lea rax, [Triple]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Next>:    lea    rax,[rip+0xfffffffffffffff2]        # 0x555555555150 <Triple.Triple_Calculate>
(gdb) stepi
(gdb) info registers
* rax 0x555555555150     93824992235856         r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555515e     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555150` goes into `rax`.
- **Registers:**  `rax` was `0x3` and is now `0x555555555150`. `rip` was `0x555555555157` and is now `0x55555555515e`. The instruction is 7 bytes long (`48 8d 05 f2 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 39, line 61: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Next+7>:    lea    rdi,[rip+0x2eab]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x555555555150     93824992235856         r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555165     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe730` and is now `0x555555558010`. `rip` was `0x55555555515e` and is now `0x555555555165`. The instruction is 7 bytes long (`48 8d 3d ab 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 39, line 62: `movzx esi, byte [rax+rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555555153
0x555555555153 <Triple.Triple_Calculate+3>:    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x555555555150     93824992235856         r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
* rsi 0xc3               195                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555169     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555555153
0x555555555153 <Triple.Triple_Calculate+3>:    0xc3
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555555150` and `rbx` holds `3`. It calculates `rax+rbx` and gets `0x555555555153`. It takes the small number `0xc3` (with a sign that is -61) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 195 (in hex `0xc3`).
- **Registers:**  `rsi` was `0x7fffffffe761` and is now `0xc3`. `rip` was `0x555555555165` and is now `0x555555555169`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555555153`: `c3`. The lowest byte stands first. Reading does not change them.

#### Step 30 of 39, line 63: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0xc3               195                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555516b     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55555150`.
- **Registers:**  `rax` was `0x555555555150` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 39, line 64: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
* rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555170     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0xc3` and is now `0x7fffffffe761`. `rdi` was `0x555555558010` and is now `0x7fffffffe730`. `rip` was `0x55555555516b` and is now `0x555555555170`. The instruction is 5 bytes long (`e8 d0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 39, line 65: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555172     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 39, line 66: `cmp ebx, Triple_End-Triple`

*compare with its size*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+27>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555175     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `4`. Secretly it subtracts: 4 − 4 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555172` and is now `0x555555555175`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 39, line 67: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555175 <main.main_Next+30>:    jl     0x555555555157 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555177     <main.main_Next+32>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555175` and is now `0x555555555177`. The instruction is 2 bytes long (`7c e0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 39, line 68: `mov edi, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+32>:    mov    edi,0xa
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffe761     140737488349025        r13 0x1                1                      fs     0x0                0
* rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555517c     <main.main_Next+37>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe730` (with a sign that is -6352). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe730` and is now `0xa`. `rip` was `0x555555555177` and is now `0x55555555517c`. The instruction is 5 bytes long (`bf 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 39, line 69: `call putchar wrt ..plt`

*end the line*

```text
(gdb) x/i $rip
=> 0x55555555517c <main.main_Next+37>:    call   0x555555555030 <putchar@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555181
(gdb) continue
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
* rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
* rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffea48     140737488349768        es     0x0                0
* rsi 0x55555555901d     93824992251933         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555181     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0xa`. `rcx` was `0x0` and is now `0x7ffff7e14750`. `rdx` was `0x0` and is now `0x7ffff7e14750`. `rsi` was `0x7fffffffe761` and is now `0x55555555901d`. `rdi` was `0xa` and is now `0x7ffff7e13580`. `rip` was `0x55555555517c` and is now `0x555555555181`. The instruction is 5 bytes long (`e8 af fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 39, line 71: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x55555555901d     93824992251933         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555183     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 10 (in hex `0xa`).
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rip` was `0x555555555181` and is now `0x555555555183`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 39, line 72: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555183 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x55555555901d     93824992251933         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe918     0x7fffffffe918       * rip    0x555555555184     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe918:    0x00007ffff7c2a601    0x00007fffffffea00
0x7fffffffe928:    0x00007fffffffea48    0x00000001f7fc0000
0x7fffffffe938:    0x0000555555555154    0x00007fffffffe980
0x7fffffffe948:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe910` becomes `0x7fffffffe918`.
- **Registers:**  `rbx` was `0x4` and is now `0x0`. `rsp` was `0x7fffffffe910` and is now `0x7fffffffe918`. `rip` was `0x555555555183` and is now `0x555555555184`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe910`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 39 of 39, line 73: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x55555555901d     93824992251933         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe920     0x7fffffffe920       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555154
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
0x7fffffffe950:    0x0000000000000000    0x901c840d428e7cfc
(gdb) x/6xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe918` and is now `0x7fffffffe920`. `rip` was `0x555555555184` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe918`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**2 lines did not run.** Nothing in our recording leads there. You find the words for each line above:

`43` `lea eax, [rdi+rdi*2]`<br>`44` `ret`

---

## `sections.asm`: the source code

```nasm
;
; FILE: sections.asm
;
; DESCRIPTION:
; Lists the sections of its own file.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

MOST                          equ 4096                          ; how much of the file we read

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Mode_Read:
  db        "rb", 0                                             ; read bytes
Path:
  db        "/proc/self/exe", 0                                 ; Linux: always this program
Text:
  db        "kind %08X  rights %d  %6ld bytes", 10, 0           ; line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Bytes:
  resb      MOST                                                ; the beginning of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads the beginning of its own file.
;
; @details The system knows where the file lies.
;
; @param   None
; @retval  eax  how many bytes were read
;
Load_Myself:
.Load_Myself_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rdi, [Path]                                         ; load address of the name
  lea       rsi, [Mode_Read]                                    ; load address of the way
  call      fopen wrt ..plt                                     ; open the file
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Bytes]                                        ; place 1: address in memory
  mov       esi, 1                                              ; place 2: bytes of one thing
  mov       edx, MOST                                           ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fread wrt ..plt                                     ; read the beginning
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
.Load_Myself_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Walks through the list of sections or segments.
;
; @details Every entry is a struct with a fixed size.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  call      Load_Myself                                         ; read the file
  lea       rbx, [Bytes]                                        ; load address of the bytes
  movzx     r12d, word [rbx+56]                                 ; load the number of segments
  add       rbx, [rbx+32]                                       ; the list begins at this place
.main_Next:
  mov       esi, [rbx]                                          ; load the kind of segment
  mov       edx, [rbx+4]                                        ; load what is allowed
  mov       rcx, [rbx+32]                                       ; load the size in the file
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  add       rbx, 56                                             ; every entry has 56 bytes
  dec       r12d                                                ; one entry less
  jnz       .main_Next                                          ; repeat for all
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
| 14       | `extern fclose`                                           | `fclose` is not in this file. The linker finds it in a library. |
| 15       | `extern fopen`                                            | `fopen` is not in this file. The linker finds it in a library. |
| 16       | `extern fread`                                            | `fread` is not in this file. The linker finds it in a library. |
| 17       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 19       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `MOST equ 4096`                                           | It gives a number a name: `MOST` means `4096` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 28       | `Mode_Read:`                                              | A name for the memory that follows. In the code, `Mode_Read` is the address of its first byte, and `[Mode_Read]` is what lies there. |
| 29       | `db "rb", 0`                                              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 30       | `Path:`                                                   | A name for the memory that follows. In the code, `Path` is the address of its first byte, and `[Path]` is what lies there. |
| 31       | `db "/proc/self/exe", 0`                                  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 32       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 33       | `db "kind %08X rights %d %6ld bytes", 10, 0`              | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 39       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 40       | `Bytes:`                                                  | A name for the memory that follows. In the code, `Bytes` is the address of its first byte, and `[Bytes]` is what lies there. |
| 41       | `resb MOST`                                               | It reserves room in memory: `MOST` times 1 byte. It is 0 when the program starts. |
| 47       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 57       | `Load_Myself:`                                            | The function `Load_Myself` begins here. What it does: Reads the beginning of its own file. |
| 58       | `.Load_Myself_Push_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Load_Myself_Push_Registers`. |
| 59       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 60       | `lea rdi, [Path]`                                         | It works out the address of `Path` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `lea rsi, [Mode_Read]`                                    | It works out the address of `Mode_Read` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `call fopen wrt ..plt`                                    | It calls the function `fopen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fopen`. When `fopen` is done, its `ret` comes back to the next line. What `fopen` does: opens a file. The words `wrt ..plt` let the linker find it in a library. |
| 63       | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 64       | `lea rdi, [Bytes]`                                        | It works out the address of `Bytes` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `mov esi, 1`                                              | It puts the number 1 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 66       | `mov edx, MOST`                                           | It puts the number `MOST` (that is 4096) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 67       | `mov rcx, rbx`                                            | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 68       | `call fread wrt ..plt`                                    | It calls the function `fread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fread`. When `fread` is done, its `ret` comes back to the next line. What `fread` does: reads bytes from a file. The words `wrt ..plt` let the linker find it in a library. |
| 69       | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 70       | `call fclose wrt ..plt`                                   | It calls the function `fclose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fclose`. When `fclose` is done, its `ret` comes back to the next line. What `fclose` does: closes a file. The words `wrt ..plt` let the linker find it in a library. |
| 71       | `.Load_Myself_Pop_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Load_Myself_Pop_Registers`. |
| 72       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 73       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 83       | `main:`                                                   | The function `main` begins here. What it does: Walks through the list of sections or segments. |
| 84       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 85       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 86       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 87       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 88       | `call Load_Myself`                                        | It calls the function `Load_Myself`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Myself`. When `Load_Myself` is done, its `ret` comes back to the next line. What `Load_Myself` does: Reads the beginning of its own file. |
| 89       | `lea rbx, [Bytes]`                                        | It works out the address of `Bytes` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 90       | `movzx r12d, word [rbx+56]`                               | It copies the number in memory at the address in `rbx` plus 56 (2 bytes) into the larger register `r12d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 91       | `add rbx, [rbx+32]`                                       | It adds the number in memory at the address in `rbx` plus 32 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 92       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 93       | `mov esi, [rbx]`                                          | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 94       | `mov edx, [rbx+4]`                                        | It goes to the memory at the address in `rbx` plus 4, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 95       | `mov rcx, [rbx+32]`                                       | It goes to the memory at the address in `rbx` plus 32, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 96       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 97       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 98       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 99       | `add rbx, 56`                                             | It adds the number 56 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 100      | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 101      | `jnz .main_Next`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 102      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 103      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 104      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 105      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 106      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 107      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 113      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `sections` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK065
$ nasm -f elf64 sections.asm
$ gcc sections.o -o sections
$ gdb -q ./sections
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00005555555551aa in main ()
(gdb) x/i $rip
=> 0x5555555551aa <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 65 sections
```

#### Step 1 of 152, line 85: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551aa <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x5555555551aa` and is now `0x5555555551ab`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 152, line 86: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ab <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551ad     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x00005555555551aa    0x00007fffffffea20
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeae8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551ab` and is now `0x5555555551ad`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `e8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeae8`.

#### Step 3 of 152, line 87: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ad <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551b1     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x5555555551ad` and is now `0x5555555551b1`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 152, line 88: `call Load_Myself`

*read the file*

```text
(gdb) x/i $rip
=> 0x5555555551b1 <main+7>:    call   0x555555555170 <Load_Myself.Load_Myself_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555170     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551b6    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551b6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Load_Myself`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551b1` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `b6 51 55 55 55 55 00 00`. As a number that is `0x5555555551b6`.

#### Step 5 of 152, line 59: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555170 <Load_Myself.Load_Myself_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555171     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00005555555551b6
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe998` becomes `0x7fffffffe990`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555170` and is now `0x555555555171`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe990`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 6 of 152, line 60: `lea rdi, [Path]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555555171 <Load_Myself.Load_Myself_Push_Registers+1>:    lea    rdi,[rip+0x2e9b]        # 0x555555558013
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555178     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00005555555551b6
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558013` goes into `rdi`. This is the address of `Path`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558013`. `rip` was `0x555555555171` and is now `0x555555555178`. The instruction is 7 bytes long (`48 8d 3d 9b 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 152, line 61: `lea rsi, [Mode_Read]`

*load address of the way*

```text
(gdb) x/i $rip
=> 0x555555555178 <Load_Myself.Load_Myself_Push_Registers+8>:    lea    rsi,[rip+0x2e91]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555517f     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00005555555551b6
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rsi`. This is the address of `Mode_Read`.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x555555558010`. `rip` was `0x555555555178` and is now `0x55555555517f`. The instruction is 7 bytes long (`48 8d 35 91 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 152, line 62: `call fopen wrt ..plt`

*open the file*

```text
(gdb) x/i $rip
=> 0x55555555517f <Load_Myself.Load_Myself_Push_Registers+15>:    call   0x555555555060 <fopen@plt>
(gdb) nexti
(gdb) info registers
* rax 0x55555555a010     93824992256016       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x3                3                    * r11 0x202              514                    ds     0x0                0
* rdx 0x8                8                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555184     <Load_Myself.Load_M…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00005555555551b6
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `fopen wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x55555555a010`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x55555555a010`. `rcx` was `0x555555557da8` and is now `0x3`. `rdx` was `0x7fffffffeaf8` and is now `0x8`. `rsi` was `0x555555558010` and is now `0x2c`. `rdi` was `0x555555558013` and is now `0x555555558012`. `r8` was `0x7ffff7e12680` and is now `0x0`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r11` was `0x203` and is now `0x202`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 dc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 152, line 63: `mov rbx, rax`

*keep the file*

```text
(gdb) x/i $rip
=> 0x555555555184 <Load_Myself.Load_Myself_Push_Registers+20>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x55555555a010     93824992256016         r9  0x0                0                      cs     0x33               51
* rbx 0x55555555a010     93824992256016         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555187     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00005555555551b6
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x55555555a010`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x55555555a010`. `rip` was `0x555555555184` and is now `0x555555555187`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 152, line 64: `lea rdi, [Bytes]`

*place 1: address in memory*

```text
(gdb) x/i $rip
=> 0x555555555187 <Load_Myself.Load_Myself_Push_Registers+23>:    lea    rdi,[rip+0x2eba]        # 0x555555558048
(gdb) stepi
(gdb) info registers
  rax 0x55555555a010     93824992256016         r9  0x0                0                      cs     0x33               51
  rbx 0x55555555a010     93824992256016         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558048     93824992247880         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555518e     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00005555555551b6
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558048` goes into `rdi`. This is the address of `Text+38`.
- **Registers:**  `rdi` was `0x555555558012` and is now `0x555555558048`. `rip` was `0x555555555187` and is now `0x55555555518e`. The instruction is 7 bytes long (`48 8d 3d ba 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 152, line 65: `mov esi, 1`

*place 2: bytes of one thing*

```text
(gdb) x/i $rip
=> 0x55555555518e <Load_Myself.Load_Myself_Push_Registers+30>:    mov    esi,0x1
(gdb) stepi
(gdb) info registers
  rax 0x55555555a010     93824992256016         r9  0x0                0                      cs     0x33               51
  rbx 0x55555555a010     93824992256016         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558048     93824992247880         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555193     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00005555555551b6
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It puts the number `1` into `esi`. That fills 4 bytes. Before, `esi` held 44 (in hex `0x2c`). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2c` and is now `0x1`. `rip` was `0x55555555518e` and is now `0x555555555193`. The instruction is 5 bytes long (`be 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 152, line 66: `mov edx, MOST`

*place 3: how many things*

```text
(gdb) x/i $rip
=> 0x555555555193 <Load_Myself.Load_Myself_Push_Registers+35>:    mov    edx,0x1000
(gdb) stepi
(gdb) info registers
  rax 0x55555555a010     93824992256016         r9  0x0                0                      cs     0x33               51
  rbx 0x55555555a010     93824992256016         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
* rdx 0x1000             4096                   r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558048     93824992247880         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555198     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00005555555551b6
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `edx`. That fills 4 bytes. Before, `edx` held `8`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x8` and is now `0x1000`. `rip` was `0x555555555193` and is now `0x555555555198`. The instruction is 5 bytes long (`ba 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 152, line 67: `mov rcx, rbx`

*place 4: the file*

```text
(gdb) x/i $rip
=> 0x555555555198 <Load_Myself.Load_Myself_Push_Registers+40>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x55555555a010     93824992256016         r9  0x0                0                      cs     0x33               51
  rbx 0x55555555a010     93824992256016         r10 0x0                0                      ss     0x2b               43
* rcx 0x55555555a010     93824992256016         r11 0x202              514                    ds     0x0                0
  rdx 0x1000             4096                   r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558048     93824992247880         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555519b     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00005555555551b6
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is `0x55555555a010`. Before, `rcx` held `3`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x3` and is now `0x55555555a010`. `rip` was `0x555555555198` and is now `0x55555555519b`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 152, line 68: `call fread wrt ..plt`

*read the beginning*

```text
(gdb) x/i $rip
=> 0x55555555519b <Load_Myself.Load_Myself_Push_Registers+43>:    call   0x555555555030 <fread@plt>
(gdb) nexti
(gdb) info registers
* rax 0x1000             4096                   r9  0x0                0                      cs     0x33               51
  rbx 0x55555555a010     93824992256016         r10 0x0                0                      ss     0x2b               43
* rcx 0x55555555a0f0     93824992256240         r11 0x202              514                    ds     0x0                0
* rdx 0x55555555a0f0     93824992256240         r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x555555558048     93824992247880         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551a0     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00005555555551b6
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `fread wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 4096 (in hex `0x1000`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x55555555a010` and is now `0x1000`. `rcx` was `0x55555555a010` and is now `0x55555555a0f0`. `rdx` was `0x1000` and is now `0x55555555a0f0`. `rsi` was `0x1` and is now `0x555555558048`. `rdi` was `0x555555558048` and is now `0x3`. `rip` was `0x55555555519b` and is now `0x5555555551a0`. The instruction is 5 bytes long (`e8 90 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 152, line 69: `mov rdi, rbx`

*load the file*

```text
(gdb) x/i $rip
=> 0x5555555551a0 <Load_Myself.Load_Myself_Push_Registers+48>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1000             4096                   r9  0x0                0                      cs     0x33               51
  rbx 0x55555555a010     93824992256016         r10 0x0                0                      ss     0x2b               43
  rcx 0x55555555a0f0     93824992256240         r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a0f0     93824992256240         r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558048     93824992247880         r13 0x1                1                      fs     0x0                0
* rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551a3     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00005555555551b6
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x55555555a010`. Before, `rdi` held `3`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x3` and is now `0x55555555a010`. `rip` was `0x5555555551a0` and is now `0x5555555551a3`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 152, line 70: `call fclose wrt ..plt`

*close it*

```text
(gdb) x/i $rip
=> 0x5555555551a3 <Load_Myself.Load_Myself_Push_Registers+51>:    call   0x555555555040 <fclose@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551a8
(gdb) continue
(gdb) info registers
* rax 0x0                0                    * r9  0xab3e4db55722c972 -6107358603421496974   cs     0x33               51
  rbx 0x55555555a010     93824992256016       * r10 0x1e1              481                    ss     0x2b               43
* rcx 0x55555555a        22906492250          * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x55555555a1f0     93824992256496         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551a8     <Load_Myself.Load_M…   gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00005555555551b6
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `fclose wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1000` and is now `0x0`. `rcx` was `0x55555555a0f0` and is now `0x55555555a`. `rdx` was `0x55555555a0f0` and is now `0xf`. `rsi` was `0x555555558048` and is now `0x55555555a1f0`. `r8` was `0x0` and is now `0x1e0`. `r9` was `0x0` and is now `0xab3e4db55722c972`. `r10` was `0x0` and is now `0x1e1`. `r11` was `0x202` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551a3` and is now `0x5555555551a8`. The instruction is 5 bytes long (`e8 98 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 152, line 72: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Load_Myself.Load_Myself_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xab3e4db55722c972 -6107358603421496974   cs     0x33               51
* rbx 0x0                0                      r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555555a        22906492250            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555a1f0     93824992256496         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x5555555551a9     <Load_Myself.Load_M…   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551b6    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe990` becomes `0x7fffffffe998`.
- **Registers:**  `rbx` was `0x55555555a010` and is now `0x0`. `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `rip` was `0x5555555551a8` and is now `0x5555555551a9`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe990`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 18 of 152, line 73: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551a9 <Load_Myself.Load_Myself_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xab3e4db55722c972 -6107358603421496974   cs     0x33               51
  rbx 0x0                0                      r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555555a        22906492250            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555a1f0     93824992256496         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551b6     <main+12>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551b6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x5555555551a9` and is now `0x5555555551b6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `b6 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 19 of 152, line 89: `lea rbx, [Bytes]`

*load address of the bytes*

```text
(gdb) x/i $rip
=> 0x5555555551b6 <main+12>:    lea    rbx,[rip+0x2e8b]        # 0x555555558048
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xab3e4db55722c972 -6107358603421496974   cs     0x33               51
* rbx 0x555555558048     93824992247880         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555555a        22906492250            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555a1f0     93824992256496         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551bd     <main+19>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558048` goes into `rbx`. This is the address of `Text+38`.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558048`. `rip` was `0x5555555551b6` and is now `0x5555555551bd`. The instruction is 7 bytes long (`48 8d 1d 8b 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 152, line 90: `movzx r12d, word [rbx+56]`

*load the number of segments*

```text
(gdb) x/i $rip
=> 0x5555555551bd <main+19>:    movzx  r12d,WORD PTR [rbx+0x38]
(gdb) x/2xb 0x555555558080
0x555555558080:    0x0e    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xab3e4db55722c972 -6107358603421496974   cs     0x33               51
  rbx 0x555555558048     93824992247880         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555555a        22906492250            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                   * r12 0xe                14                     es     0x0                0
  rsi 0x55555555a1f0     93824992256496         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c2     <main+24>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/2xb 0x555555558080
0x555555558080:    0x0e    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558048`. It calculates `rbx+0x38` and gets `0x555555558080`. That is the place that we call `Text+94`. It takes the small number 14 (in hex `0xe`) from the memory at `[rbx+56]` (2 bytes) and puts it into the larger `r12d` (4 bytes). The new upper bits are filled with 0. The result is 14 (in hex `0xe`).
- **Registers:**  `r12` was `0x7fffffffeae8` and is now `0xe`. `rip` was `0x5555555551bd` and is now `0x5555555551c2`. The instruction is 5 bytes long (`44 0f b7 63 38`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558080` (`Text+94`): `0e 00`. The lowest byte stands first. Reading does not change them. As a number that is 14 (in hex `0xe`).

#### Step 21 of 152, line 91: `add rbx, [rbx+32]`

*the list begins at this place*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <main+24>:    add    rbx,QWORD PTR [rbx+0x20]
(gdb) x/8xb 0x555555558068
0x555555558068:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xab3e4db55722c972 -6107358603421496974   cs     0x33               51
* rbx 0x555555558088     93824992247944         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555555a        22906492250            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0xe                14                     es     0x0                0
  rsi 0x55555555a1f0     93824992256496         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c6     <main.main_Next>    gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/8xb 0x555555558068
0x555555558068:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558048`. It calculates `rbx+0x20` and gets `0x555555558068`. That is the place that we call `Text+70`. `rbx` held `0x555555558048`. The memory at `[rbx+32]` holds 64 (in hex `0x40`). The processor calculates 0x555555558048 + 64 = 0x555555558088 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558048` and is now `0x555555558088`. `rip` was `0x5555555551c2` and is now `0x5555555551c6`. The instruction is 4 bytes long (`48 03 5b 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558068` (`Text+70`): `40 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 64 (in hex `0x40`).

#### Step 22 of 152, line 93: `mov esi, [rbx]`

*load the kind of segment*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <main.main_Next>:    mov    esi,DWORD PTR [rbx]
(gdb) x/4xb 0x555555558088
0x555555558088:    0x06    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xab3e4db55722c972 -6107358603421496974   cs     0x33               51
  rbx 0x555555558088     93824992247944         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555555a        22906492250            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0xe                14                     es     0x0                0
* rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c8     <main.main_Next+2>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/4xb 0x555555558088
0x555555558088:    0x06    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558088`. That is the address: `0x555555558088`. That is the place that we call `Text+102`. It copies 4 bytes from the memory at `[rbx]` into `esi`. The number is `6`. Before, `esi` held `0x5555a1f0`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x55555555a1f0` and is now `0x6`. `rip` was `0x5555555551c6` and is now `0x5555555551c8`. The instruction is 2 bytes long (`8b 33`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558088` (`Text+102`): `06 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `6`.

#### Step 23 of 152, line 94: `mov edx, [rbx+4]`

*load what is allowed*

```text
(gdb) x/i $rip
=> 0x5555555551c8 <main.main_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x55555555808c
0x55555555808c:    0x04    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xab3e4db55722c972 -6107358603421496974   cs     0x33               51
  rbx 0x555555558088     93824992247944         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555555a        22906492250            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x4                4                      r12 0xe                14                     es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551cb     <main.main_Next+5>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/4xb 0x55555555808c
0x55555555808c:    0x04    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558088`. It calculates `rbx+0x4` and gets `0x55555555808c`. That is the place that we call `Text+106`. It copies 4 bytes from the memory at `[rbx+4]` into `edx`. The number is `4`. Before, `edx` held 15 (in hex `0xf`). That old number is gone now. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0xf` and is now `0x4`. `rip` was `0x5555555551c8` and is now `0x5555555551cb`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555808c` (`Text+106`): `04 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `4`.

#### Step 24 of 152, line 95: `mov rcx, [rbx+32]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x5555555551cb <main.main_Next+5>:    mov    rcx,QWORD PTR [rbx+0x20]
(gdb) x/8xb 0x5555555580a8
0x5555555580a8:    0x10    0x03    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xab3e4db55722c972 -6107358603421496974   cs     0x33               51
  rbx 0x555555558088     93824992247944         r10 0x1e1              481                    ss     0x2b               43
* rcx 0x310              784                    r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x4                4                      r12 0xe                14                     es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551cf     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/8xb 0x5555555580a8
0x5555555580a8:    0x10    0x03    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558088`. It calculates `rbx+0x20` and gets `0x5555555580a8`. That is the place that we call `Text+134`. It copies 8 bytes from the memory at `[rbx+32]` into `rcx`. The number is 784 (in hex `0x310`). Before, `rcx` held `0x55555555a`. That old number is gone now. The memory at `[rbx+32]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x55555555a` and is now `0x310`. `rip` was `0x5555555551cb` and is now `0x5555555551cf`. The instruction is 4 bytes long (`48 8b 4b 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555580a8` (`Text+134`): `10 03 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 784 (in hex `0x310`).

#### Step 25 of 152, line 96: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551cf <main.main_Next+9>:    lea    rdi,[rip+0x2e4c]        # 0x555555558022
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xab3e4db55722c972 -6107358603421496974   cs     0x33               51
  rbx 0x555555558088     93824992247944         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x310              784                    r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x4                4                      r12 0xe                14                     es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d6     <main.main_Next+16>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558022` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x55555555a010` and is now `0x555555558022`. `rip` was `0x5555555551cf` and is now `0x5555555551d6`. The instruction is 7 bytes long (`48 8d 3d 4c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 152, line 97: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551d6 <main.main_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xab3e4db55722c972 -6107358603421496974   cs     0x33               51
  rbx 0x555555558088     93824992247944         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x310              784                    r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x4                4                      r12 0xe                14                     es     0x0                0
  rsi 0x6                6                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d8     <main.main_Next+18>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x5555555551d6` and is now `0x5555555551d8`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 152, line 98: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <main.main_Next+18>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x26               38                   * r9  0x0                0                      cs     0x33               51
  rbx 0x555555558088     93824992247944       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0xe                14                     es     0x0                0
* rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551dd     <main.main_Next+23>   gs_base 0x0                0
* r8  0x26               38                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 38 (in hex `0x26`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x26`. `rcx` was `0x310` and is now `0x0`. `rdx` was `0x4` and is now `0x0`. `rsi` was `0x6` and is now `0x7fffffffe7f0`. `rdi` was `0x555555558022` and is now `0x7fffffffe7c0`. `r8` was `0x1e0` and is now `0x26`. `r9` was `0xab3e4db55722c972` and is now `0x0`. `r10` was `0x1e1` and is now `0x1010`. `rip` was `0x5555555551d8` and is now `0x5555555551dd`. The instruction is 5 bytes long (`e8 73 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 28 of 152, line 99: `add rbx, 56`

*every entry has 56 bytes*

```text
(gdb) x/i $rip
=> 0x5555555551dd <main.main_Next+23>:    add    rbx,0x38
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555555580c0     93824992248000         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0xe                14                     es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e1     <main.main_Next+27>   gs_base 0x0                0
  r8  0x26               38                   * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x555555558088`. The processor calculates 0x555555558088 + 56 = 0x5555555580c0 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558088` and is now `0x5555555580c0`. `rip` was `0x5555555551dd` and is now `0x5555555551e1`. The instruction is 4 bytes long (`48 83 c3 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 152, line 100: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x5555555551e1 <main.main_Next+27>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580c0     93824992248000         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0xd                13                     es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e4     <main.main_Next+30>   gs_base 0x0                0
  r8  0x26               38                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held 14 (in hex `0xe`). `dec` subtracts 1, and now it holds 13 (in hex `0xd`).
- **Registers:**  `r12` was `0xe` and is now `0xd`. `rip` was `0x5555555551e1` and is now `0x5555555551e4`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 152, line 101: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551e4 <main.main_Next+30>:    jne    0x5555555551c6 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580c0     93824992248000         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0xd                13                     es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c6     <main.main_Next>    gs_base 0x0                0
  r8  0x26               38                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551e4` and is now `0x5555555551c6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 152, line 93: `mov esi, [rbx]`

*load the kind of segment*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <main.main_Next>:    mov    esi,DWORD PTR [rbx]
(gdb) x/4xb 0x5555555580c0
0x5555555580c0:    0x03    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580c0     93824992248000         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0xd                13                     es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c8     <main.main_Next+2>   gs_base 0x0                0
  r8  0x26               38                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/4xb 0x5555555580c0
0x5555555580c0:    0x03    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555580c0`. That is the address: `0x5555555580c0`. That is the place that we call `Text+158`. It copies 4 bytes from the memory at `[rbx]` into `esi`. The number is `3`. Before, `esi` held `0xffffe7f0` (with a sign that is -6160). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f0` and is now `0x3`. `rip` was `0x5555555551c6` and is now `0x5555555551c8`. The instruction is 2 bytes long (`8b 33`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555580c0` (`Text+158`): `03 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `3`.

#### Step 32 of 152, line 94: `mov edx, [rbx+4]`

*load what is allowed*

```text
(gdb) x/i $rip
=> 0x5555555551c8 <main.main_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555555580c4
0x5555555580c4:    0x04    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580c0     93824992248000         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x4                4                      r12 0xd                13                     es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551cb     <main.main_Next+5>   gs_base 0x0                0
  r8  0x26               38                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/4xb 0x5555555580c4
0x5555555580c4:    0x04    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555580c0`. It calculates `rbx+0x4` and gets `0x5555555580c4`. That is the place that we call `Text+162`. It copies 4 bytes from the memory at `[rbx+4]` into `edx`. The number is `4`. Before, `edx` held `0`. That old number is gone now. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x4`. `rip` was `0x5555555551c8` and is now `0x5555555551cb`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555580c4` (`Text+162`): `04 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `4`.

#### Step 33 of 152, line 95: `mov rcx, [rbx+32]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x5555555551cb <main.main_Next+5>:    mov    rcx,QWORD PTR [rbx+0x20]
(gdb) x/8xb 0x5555555580e0
0x5555555580e0:    0x1c    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580c0     93824992248000         r10 0x1010             4112                   ss     0x2b               43
* rcx 0x1c               28                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x4                4                      r12 0xd                13                     es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551cf     <main.main_Next+9>   gs_base 0x0                0
  r8  0x26               38                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/8xb 0x5555555580e0
0x5555555580e0:    0x1c    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555580c0`. It calculates `rbx+0x20` and gets `0x5555555580e0`. That is the place that we call `Text+190`. It copies 8 bytes from the memory at `[rbx+32]` into `rcx`. The number is 28 (in hex `0x1c`). Before, `rcx` held `0`. That old number is gone now. The memory at `[rbx+32]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x0` and is now `0x1c`. `rip` was `0x5555555551cb` and is now `0x5555555551cf`. The instruction is 4 bytes long (`48 8b 4b 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555580e0` (`Text+190`): `1c 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 28 (in hex `0x1c`).

#### Step 34 of 152, line 96: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551cf <main.main_Next+9>:    lea    rdi,[rip+0x2e4c]        # 0x555555558022
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580c0     93824992248000         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x1c               28                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x4                4                      r12 0xd                13                     es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d6     <main.main_Next+16>   gs_base 0x0                0
  r8  0x26               38                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558022` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558022`. `rip` was `0x5555555551cf` and is now `0x5555555551d6`. The instruction is 7 bytes long (`48 8d 3d 4c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 152, line 97: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551d6 <main.main_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580c0     93824992248000         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x1c               28                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x4                4                      r12 0xd                13                     es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d8     <main.main_Next+18>   gs_base 0x0                0
  r8  0x26               38                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 38 (in hex `0x26`).
- **Registers:**  `rax` was `0x26` and is now `0x0`. `rip` was `0x5555555551d6` and is now `0x5555555551d8`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 152, line 98: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <main.main_Next+18>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580c0     93824992248000       * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0xd                13                     es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551dd     <main.main_Next+23>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 38 (in hex `0x26`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x26`. `rcx` was `0x1c` and is now `0x0`. `rdx` was `0x4` and is now `0x0`. `rsi` was `0x3` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558022` and is now `0x7fffffffe7c0`. `r8` was `0x26` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x5555555551d8` and is now `0x5555555551dd`. The instruction is 5 bytes long (`e8 73 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 152, line 99: `add rbx, 56`

*every entry has 56 bytes*

```text
(gdb) x/i $rip
=> 0x5555555551dd <main.main_Next+23>:    add    rbx,0x38
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555555580f8     93824992248056         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xd                13                     es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e1     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x5555555580c0`. The processor calculates 0x5555555580c0 + 56 = 0x5555555580f8 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555555580c0` and is now `0x5555555580f8`. `rip` was `0x5555555551dd` and is now `0x5555555551e1`. The instruction is 4 bytes long (`48 83 c3 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 152, line 100: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x5555555551e1 <main.main_Next+27>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580f8     93824992248056         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0xc                12                     es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e4     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held 13 (in hex `0xd`). `dec` subtracts 1, and now it holds 12 (in hex `0xc`).
- **Registers:**  `r12` was `0xd` and is now `0xc`. `rip` was `0x5555555551e1` and is now `0x5555555551e4`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 152, line 101: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551e4 <main.main_Next+30>:    jne    0x5555555551c6 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580f8     93824992248056         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc                12                     es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c6     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551e4` and is now `0x5555555551c6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 152, line 93: `mov esi, [rbx]`

*load the kind of segment*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <main.main_Next>:    mov    esi,DWORD PTR [rbx]
(gdb) x/4xb 0x5555555580f8
0x5555555580f8:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580f8     93824992248056         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc                12                     es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c8     <main.main_Next+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/4xb 0x5555555580f8
0x5555555580f8:    0x01    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555580f8`. That is the address: `0x5555555580f8`. That is the place that we call `Text+214`. It copies 4 bytes from the memory at `[rbx]` into `esi`. The number is `1`. Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0x1`. `rip` was `0x5555555551c6` and is now `0x5555555551c8`. The instruction is 2 bytes long (`8b 33`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555580f8` (`Text+214`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 41 of 152, line 94: `mov edx, [rbx+4]`

*load what is allowed*

```text
(gdb) x/i $rip
=> 0x5555555551c8 <main.main_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555555580fc
0x5555555580fc:    0x04    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580f8     93824992248056         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x4                4                      r12 0xc                12                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551cb     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/4xb 0x5555555580fc
0x5555555580fc:    0x04    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555580f8`. It calculates `rbx+0x4` and gets `0x5555555580fc`. That is the place that we call `Text+218`. It copies 4 bytes from the memory at `[rbx+4]` into `edx`. The number is `4`. Before, `edx` held `0`. That old number is gone now. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x4`. `rip` was `0x5555555551c8` and is now `0x5555555551cb`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555580fc` (`Text+218`): `04 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `4`.

#### Step 42 of 152, line 95: `mov rcx, [rbx+32]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x5555555551cb <main.main_Next+5>:    mov    rcx,QWORD PTR [rbx+0x20]
(gdb) x/8xb 0x555555558118
0x555555558118:    0xb0    0x06    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580f8     93824992248056         r10 0x1                1                      ss     0x2b               43
* rcx 0x6b0              1712                   r11 0x0                0                      ds     0x0                0
  rdx 0x4                4                      r12 0xc                12                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551cf     <main.main_Next+9>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/8xb 0x555555558118
0x555555558118:    0xb0    0x06    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555580f8`. It calculates `rbx+0x20` and gets `0x555555558118`. That is the place that we call `Text+246`. It copies 8 bytes from the memory at `[rbx+32]` into `rcx`. The number is 1712 (in hex `0x6b0`). Before, `rcx` held `0`. That old number is gone now. The memory at `[rbx+32]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x0` and is now `0x6b0`. `rip` was `0x5555555551cb` and is now `0x5555555551cf`. The instruction is 4 bytes long (`48 8b 4b 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558118` (`Text+246`): `b0 06 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 1712 (in hex `0x6b0`).

#### Step 43 of 152, line 96: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551cf <main.main_Next+9>:    lea    rdi,[rip+0x2e4c]        # 0x555555558022
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580f8     93824992248056         r10 0x1                1                      ss     0x2b               43
  rcx 0x6b0              1712                   r11 0x0                0                      ds     0x0                0
  rdx 0x4                4                      r12 0xc                12                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d6     <main.main_Next+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558022` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558022`. `rip` was `0x5555555551cf` and is now `0x5555555551d6`. The instruction is 7 bytes long (`48 8d 3d 4c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 152, line 97: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551d6 <main.main_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580f8     93824992248056         r10 0x1                1                      ss     0x2b               43
  rcx 0x6b0              1712                   r11 0x0                0                      ds     0x0                0
  rdx 0x4                4                      r12 0xc                12                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d8     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 38 (in hex `0x26`).
- **Registers:**  `rax` was `0x26` and is now `0x0`. `rip` was `0x5555555551d6` and is now `0x5555555551d8`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 152, line 98: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <main.main_Next+18>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580f8     93824992248056         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0xc                12                     es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551dd     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 38 (in hex `0x26`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x26`. `rcx` was `0x6b0` and is now `0x0`. `rdx` was `0x4` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558022` and is now `0x7fffffffe7c0`. `rip` was `0x5555555551d8` and is now `0x5555555551dd`. The instruction is 5 bytes long (`e8 73 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 152, line 99: `add rbx, 56`

*every entry has 56 bytes*

```text
(gdb) x/i $rip
=> 0x5555555551dd <main.main_Next+23>:    add    rbx,0x38
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558130     93824992248112         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc                12                     es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e1     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x5555555580f8`. The processor calculates 0x5555555580f8 + 56 = 0x555555558130 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555555580f8` and is now `0x555555558130`. `rip` was `0x5555555551dd` and is now `0x5555555551e1`. The instruction is 4 bytes long (`48 83 c3 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 152, line 100: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x5555555551e1 <main.main_Next+27>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0xb                11                     es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e4     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held 12 (in hex `0xc`). `dec` subtracts 1, and now it holds 11 (in hex `0xb`).
- **Registers:**  `r12` was `0xc` and is now `0xb`. `rip` was `0x5555555551e1` and is now `0x5555555551e4`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 152, line 101: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551e4 <main.main_Next+30>:    jne    0x5555555551c6 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xb                11                     es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c6     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551e4` and is now `0x5555555551c6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 152, line 93: `mov esi, [rbx]`

*load the kind of segment*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <main.main_Next>:    mov    esi,DWORD PTR [rbx]
(gdb) x/4xb 0x555555558130
0x555555558130:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xb                11                     es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c8     <main.main_Next+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/4xb 0x555555558130
0x555555558130:    0x01    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558130`. That is the address: `0x555555558130`. That is the place that we call `Text+270`. It copies 4 bytes from the memory at `[rbx]` into `esi`. The number is `1`. Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0x1`. `rip` was `0x5555555551c6` and is now `0x5555555551c8`. The instruction is 2 bytes long (`8b 33`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558130` (`Text+270`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 50 of 152, line 94: `mov edx, [rbx+4]`

*load what is allowed*

```text
(gdb) x/i $rip
=> 0x5555555551c8 <main.main_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x555555558134
0x555555558134:    0x05    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x5                5                      r12 0xb                11                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551cb     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/4xb 0x555555558134
0x555555558134:    0x05    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558130`. It calculates `rbx+0x4` and gets `0x555555558134`. That is the place that we call `Text+274`. It copies 4 bytes from the memory at `[rbx+4]` into `edx`. The number is `5`. Before, `edx` held `0`. That old number is gone now. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x5`. `rip` was `0x5555555551c8` and is now `0x5555555551cb`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558134` (`Text+274`): `05 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `5`.

#### Step 51 of 152, line 95: `mov rcx, [rbx+32]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x5555555551cb <main.main_Next+5>:    mov    rcx,QWORD PTR [rbx+0x20]
(gdb) x/8xb 0x555555558150
0x555555558150:    0xfd    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0x1                1                      ss     0x2b               43
* rcx 0x1fd              509                    r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0xb                11                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551cf     <main.main_Next+9>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/8xb 0x555555558150
0x555555558150:    0xfd    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558130`. It calculates `rbx+0x20` and gets `0x555555558150`. That is the place that we call `Text+302`. It copies 8 bytes from the memory at `[rbx+32]` into `rcx`. The number is 509 (in hex `0x1fd`). Before, `rcx` held `0`. That old number is gone now. The memory at `[rbx+32]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x0` and is now `0x1fd`. `rip` was `0x5555555551cb` and is now `0x5555555551cf`. The instruction is 4 bytes long (`48 8b 4b 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558150` (`Text+302`): `fd 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 509 (in hex `0x1fd`).

#### Step 52 of 152, line 96: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551cf <main.main_Next+9>:    lea    rdi,[rip+0x2e4c]        # 0x555555558022
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0x1                1                      ss     0x2b               43
  rcx 0x1fd              509                    r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0xb                11                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d6     <main.main_Next+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558022` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558022`. `rip` was `0x5555555551cf` and is now `0x5555555551d6`. The instruction is 7 bytes long (`48 8d 3d 4c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 152, line 97: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551d6 <main.main_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0x1                1                      ss     0x2b               43
  rcx 0x1fd              509                    r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0xb                11                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d8     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 38 (in hex `0x26`).
- **Registers:**  `rax` was `0x26` and is now `0x0`. `rip` was `0x5555555551d6` and is now `0x5555555551d8`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 152, line 98: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <main.main_Next+18>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0xb                11                     es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551dd     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 38 (in hex `0x26`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x26`. `rcx` was `0x1fd` and is now `0x0`. `rdx` was `0x5` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558022` and is now `0x7fffffffe7c0`. `rip` was `0x5555555551d8` and is now `0x5555555551dd`. The instruction is 5 bytes long (`e8 73 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 152, line 99: `add rbx, 56`

*every entry has 56 bytes*

```text
(gdb) x/i $rip
=> 0x5555555551dd <main.main_Next+23>:    add    rbx,0x38
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558168     93824992248168         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xb                11                     es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e1     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x555555558130`. The processor calculates 0x555555558130 + 56 = 0x555555558168 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558130` and is now `0x555555558168`. `rip` was `0x5555555551dd` and is now `0x5555555551e1`. The instruction is 4 bytes long (`48 83 c3 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 152, line 100: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x5555555551e1 <main.main_Next+27>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558168     93824992248168         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e4     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held 11 (in hex `0xb`). `dec` subtracts 1, and now it holds 10 (in hex `0xa`).
- **Registers:**  `r12` was `0xb` and is now `0xa`. `rip` was `0x5555555551e1` and is now `0x5555555551e4`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 152, line 101: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551e4 <main.main_Next+30>:    jne    0x5555555551c6 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558168     93824992248168         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c6     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551e4` and is now `0x5555555551c6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 152, line 93: `mov esi, [rbx]`

*load the kind of segment*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <main.main_Next>:    mov    esi,DWORD PTR [rbx]
(gdb) x/4xb 0x555555558168
0x555555558168:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558168     93824992248168         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c8     <main.main_Next+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/4xb 0x555555558168
0x555555558168:    0x01    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558168`. That is the address: `0x555555558168`. That is the place that we call `Text+326`. It copies 4 bytes from the memory at `[rbx]` into `esi`. The number is `1`. Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0x1`. `rip` was `0x5555555551c6` and is now `0x5555555551c8`. The instruction is 2 bytes long (`8b 33`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558168` (`Text+326`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 59 of 152, line 94: `mov edx, [rbx+4]`

*load what is allowed*

```text
(gdb) x/i $rip
=> 0x5555555551c8 <main.main_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x55555555816c
0x55555555816c:    0x04    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558168     93824992248168         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x4                4                      r12 0xa                10                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551cb     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/4xb 0x55555555816c
0x55555555816c:    0x04    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558168`. It calculates `rbx+0x4` and gets `0x55555555816c`. That is the place that we call `Text+330`. It copies 4 bytes from the memory at `[rbx+4]` into `edx`. The number is `4`. Before, `edx` held `0`. That old number is gone now. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x4`. `rip` was `0x5555555551c8` and is now `0x5555555551cb`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555816c` (`Text+330`): `04 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `4`.

#### Step 60 of 152, line 95: `mov rcx, [rbx+32]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x5555555551cb <main.main_Next+5>:    mov    rcx,QWORD PTR [rbx+0x20]
(gdb) x/8xb 0x555555558188
0x555555558188:    0xd8    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558168     93824992248168         r10 0x1                1                      ss     0x2b               43
* rcx 0xd8               216                    r11 0x0                0                      ds     0x0                0
  rdx 0x4                4                      r12 0xa                10                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551cf     <main.main_Next+9>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/8xb 0x555555558188
0x555555558188:    0xd8    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558168`. It calculates `rbx+0x20` and gets `0x555555558188`. That is the place that we call `Text+358`. It copies 8 bytes from the memory at `[rbx+32]` into `rcx`. The number is 216 (in hex `0xd8`). Before, `rcx` held `0`. That old number is gone now. The memory at `[rbx+32]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x0` and is now `0xd8`. `rip` was `0x5555555551cb` and is now `0x5555555551cf`. The instruction is 4 bytes long (`48 8b 4b 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558188` (`Text+358`): `d8 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 216 (in hex `0xd8`).

#### Step 61 of 152, line 96: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551cf <main.main_Next+9>:    lea    rdi,[rip+0x2e4c]        # 0x555555558022
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558168     93824992248168         r10 0x1                1                      ss     0x2b               43
  rcx 0xd8               216                    r11 0x0                0                      ds     0x0                0
  rdx 0x4                4                      r12 0xa                10                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d6     <main.main_Next+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558022` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558022`. `rip` was `0x5555555551cf` and is now `0x5555555551d6`. The instruction is 7 bytes long (`48 8d 3d 4c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 152, line 97: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551d6 <main.main_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558168     93824992248168         r10 0x1                1                      ss     0x2b               43
  rcx 0xd8               216                    r11 0x0                0                      ds     0x0                0
  rdx 0x4                4                      r12 0xa                10                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d8     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 38 (in hex `0x26`).
- **Registers:**  `rax` was `0x26` and is now `0x0`. `rip` was `0x5555555551d6` and is now `0x5555555551d8`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 152, line 98: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <main.main_Next+18>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558168     93824992248168         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0xa                10                     es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551dd     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 38 (in hex `0x26`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x26`. `rcx` was `0xd8` and is now `0x0`. `rdx` was `0x4` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558022` and is now `0x7fffffffe7c0`. `rip` was `0x5555555551d8` and is now `0x5555555551dd`. The instruction is 5 bytes long (`e8 73 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 152, line 99: `add rbx, 56`

*every entry has 56 bytes*

```text
(gdb) x/i $rip
=> 0x5555555551dd <main.main_Next+23>:    add    rbx,0x38
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555555581a0     93824992248224         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e1     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x555555558168`. The processor calculates 0x555555558168 + 56 = 0x5555555581a0 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558168` and is now `0x5555555581a0`. `rip` was `0x5555555551dd` and is now `0x5555555551e1`. The instruction is 4 bytes long (`48 83 c3 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 152, line 100: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x5555555551e1 <main.main_Next+27>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581a0     93824992248224         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x9                9                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e4     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held 10 (in hex `0xa`). `dec` subtracts 1, and now it holds `9`.
- **Registers:**  `r12` was `0xa` and is now `0x9`. `rip` was `0x5555555551e1` and is now `0x5555555551e4`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 152, line 101: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551e4 <main.main_Next+30>:    jne    0x5555555551c6 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581a0     93824992248224         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x9                9                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c6     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551e4` and is now `0x5555555551c6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 152, line 93: `mov esi, [rbx]`

*load the kind of segment*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <main.main_Next>:    mov    esi,DWORD PTR [rbx]
(gdb) x/4xb 0x5555555581a0
0x5555555581a0:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581a0     93824992248224         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x9                9                      es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c8     <main.main_Next+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/4xb 0x5555555581a0
0x5555555581a0:    0x01    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555581a0`. That is the address: `0x5555555581a0`. That is the place that we call `Text+382`. It copies 4 bytes from the memory at `[rbx]` into `esi`. The number is `1`. Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0x1`. `rip` was `0x5555555551c6` and is now `0x5555555551c8`. The instruction is 2 bytes long (`8b 33`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581a0` (`Text+382`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 68 of 152, line 94: `mov edx, [rbx+4]`

*load what is allowed*

```text
(gdb) x/i $rip
=> 0x5555555551c8 <main.main_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555555581a4
0x5555555581a4:    0x06    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581a0     93824992248224         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x6                6                      r12 0x9                9                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551cb     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/4xb 0x5555555581a4
0x5555555581a4:    0x06    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555581a0`. It calculates `rbx+0x4` and gets `0x5555555581a4`. That is the place that we call `Text+386`. It copies 4 bytes from the memory at `[rbx+4]` into `edx`. The number is `6`. Before, `edx` held `0`. That old number is gone now. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x6`. `rip` was `0x5555555551c8` and is now `0x5555555551cb`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581a4` (`Text+386`): `06 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `6`.

#### Step 69 of 152, line 95: `mov rcx, [rbx+32]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x5555555551cb <main.main_Next+5>:    mov    rcx,QWORD PTR [rbx+0x20]
(gdb) x/8xb 0x5555555581c0
0x5555555581c0:    0xa4    0x02    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581a0     93824992248224         r10 0x1                1                      ss     0x2b               43
* rcx 0x2a4              676                    r11 0x0                0                      ds     0x0                0
  rdx 0x6                6                      r12 0x9                9                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551cf     <main.main_Next+9>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/8xb 0x5555555581c0
0x5555555581c0:    0xa4    0x02    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555581a0`. It calculates `rbx+0x20` and gets `0x5555555581c0`. That is the place that we call `Text+414`. It copies 8 bytes from the memory at `[rbx+32]` into `rcx`. The number is 676 (in hex `0x2a4`). Before, `rcx` held `0`. That old number is gone now. The memory at `[rbx+32]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x0` and is now `0x2a4`. `rip` was `0x5555555551cb` and is now `0x5555555551cf`. The instruction is 4 bytes long (`48 8b 4b 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581c0` (`Text+414`): `a4 02 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 676 (in hex `0x2a4`).

#### Step 70 of 152, line 96: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551cf <main.main_Next+9>:    lea    rdi,[rip+0x2e4c]        # 0x555555558022
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581a0     93824992248224         r10 0x1                1                      ss     0x2b               43
  rcx 0x2a4              676                    r11 0x0                0                      ds     0x0                0
  rdx 0x6                6                      r12 0x9                9                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d6     <main.main_Next+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558022` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558022`. `rip` was `0x5555555551cf` and is now `0x5555555551d6`. The instruction is 7 bytes long (`48 8d 3d 4c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 152, line 97: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551d6 <main.main_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581a0     93824992248224         r10 0x1                1                      ss     0x2b               43
  rcx 0x2a4              676                    r11 0x0                0                      ds     0x0                0
  rdx 0x6                6                      r12 0x9                9                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d8     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 38 (in hex `0x26`).
- **Registers:**  `rax` was `0x26` and is now `0x0`. `rip` was `0x5555555551d6` and is now `0x5555555551d8`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 152, line 98: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <main.main_Next+18>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581a0     93824992248224         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x9                9                      es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551dd     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 38 (in hex `0x26`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x26`. `rcx` was `0x2a4` and is now `0x0`. `rdx` was `0x6` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558022` and is now `0x7fffffffe7c0`. `rip` was `0x5555555551d8` and is now `0x5555555551dd`. The instruction is 5 bytes long (`e8 73 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 152, line 99: `add rbx, 56`

*every entry has 56 bytes*

```text
(gdb) x/i $rip
=> 0x5555555551dd <main.main_Next+23>:    add    rbx,0x38
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555555581d8     93824992248280         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x9                9                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e1     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x5555555581a0`. The processor calculates 0x5555555581a0 + 56 = 0x5555555581d8 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555555581a0` and is now `0x5555555581d8`. `rip` was `0x5555555551dd` and is now `0x5555555551e1`. The instruction is 4 bytes long (`48 83 c3 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 152, line 100: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x5555555551e1 <main.main_Next+27>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d8     93824992248280         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e4     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held `9`. `dec` subtracts 1, and now it holds `8`.
- **Registers:**  `r12` was `0x9` and is now `0x8`. `rip` was `0x5555555551e1` and is now `0x5555555551e4`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 152, line 101: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551e4 <main.main_Next+30>:    jne    0x5555555551c6 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d8     93824992248280         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c6     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551e4` and is now `0x5555555551c6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 152, line 93: `mov esi, [rbx]`

*load the kind of segment*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <main.main_Next>:    mov    esi,DWORD PTR [rbx]
(gdb) x/4xb 0x5555555581d8
0x5555555581d8:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d8     93824992248280         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c8     <main.main_Next+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/4xb 0x5555555581d8
0x5555555581d8:    0x02    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555581d8`. That is the address: `0x5555555581d8`. That is the place that we call `Text+438`. It copies 4 bytes from the memory at `[rbx]` into `esi`. The number is `2`. Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0x2`. `rip` was `0x5555555551c6` and is now `0x5555555551c8`. The instruction is 2 bytes long (`8b 33`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581d8` (`Text+438`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 77 of 152, line 94: `mov edx, [rbx+4]`

*load what is allowed*

```text
(gdb) x/i $rip
=> 0x5555555551c8 <main.main_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555555581dc
0x5555555581dc:    0x06    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d8     93824992248280         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x6                6                      r12 0x8                8                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551cb     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x00005555555551aa
(gdb) x/4xb 0x5555555581dc
0x5555555581dc:    0x06    0x00    0x00    0x00
(gdb) x/52xb 0x555555558010
0x555555558010:    0x72    0x62    0x00    0x2f    0x70    0x72    0x6f    0x63
0x555555558018:    0x2f    0x73    0x65    0x6c    0x66    0x2f    0x65    0x78
0x555555558020:    0x65    0x00    0x6b    0x69    0x6e    0x64    0x20    0x25
0x555555558028:    0x30    0x38    0x58    0x20    0x20    0x72    0x69    0x67
0x555555558030:    0x68    0x74    0x73    0x20    0x25    0x64    0x20    0x20
0x555555558038:    0x25    0x36    0x6c    0x64    0x20    0x62    0x79    0x74
0x555555558040:    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555581d8`. It calculates `rbx+0x4` and gets `0x5555555581dc`. That is the place that we call `Text+442`. It copies 4 bytes from the memory at `[rbx+4]` into `edx`. The number is `6`. Before, `edx` held `0`. That old number is gone now. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x6`. `rip` was `0x5555555551c8` and is now `0x5555555551cb`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581dc` (`Text+442`): `06 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `6`.

**This page shows the steps 1 to 77 of the 152 steps of `sections`.** You find all of them in the extra book [46-exe.pdf](../textbook/steps/46-exe.pdf).

---

## More Programs

The extra book [46-exe.pdf](../textbook/steps/46-exe.pdf) shows the steps of the other programs of this chapter, too: `broken` (13), `fixed` (12), `kind` (133), `order` (12).

[Back to Week 65](WEEK065.md)
