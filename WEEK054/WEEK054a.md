# Week 54a: Every Line and Every Step in GDB

This is the second notebook of [Week 54](WEEK054.md), *Files: Reading, Writing and Your Own Hex Viewer*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `write.asm`: the source code

```nasm
;
; FILE: write.asm
;
; DESCRIPTION:
; Writes a number into a file and reads it again.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern fwrite                                                   ; writes bytes into a file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "score.dat", 0                                      ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Score:
  dd        4250                                                ; number to keep
Text:
  db        "%d bytes read, score %d", 10, 0                    ; line for the result
Text_No:
  db        "There is no such file.", 10, 0                     ; line for a mistake

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes, closes, opens and reads.
;
; @details The number is cleared in between. So it must come from the file.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Name_File]                                    ; load address of the name
  lea       rsi, [Mode_Write]                                   ; load address of the way
  call      fopen wrt ..plt                                     ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Score]                                        ; place 1: address in memory
  mov       esi, 4                                              ; place 2: bytes of one thing
  mov       edx, 1                                              ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fwrite wrt ..plt                                    ; write the number
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
  mov       dword [Score], 0                                    ; forget the number
.main_Read:
  lea       rdi, [Name_File]                                    ; load address of the name
  lea       rsi, [Mode_Read]                                    ; load address of the way
  call      fopen wrt ..plt                                     ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Score]                                        ; place 1: address in memory
  mov       esi, 1                                              ; place 2: bytes of one thing
  mov       edx, 4                                              ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fread wrt ..plt                                     ; read four bytes
  mov       r12d, eax                                           ; keep how many it were
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, r12d                                           ; load the count
  mov       edx, [Score]                                        ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  jmp       .main_Pop_Registers                                 ; done
.main_No_File:
  lea       rdi, [Text_No]                                      ; load address of the line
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
| 14       | `extern fclose`                                           | `fclose` is not in this file. The linker finds it in a library. |
| 15       | `extern fopen`                                            | `fopen` is not in this file. The linker finds it in a library. |
| 16       | `extern fread`                                            | `fread` is not in this file. The linker finds it in a library. |
| 17       | `extern fwrite`                                           | `fwrite` is not in this file. The linker finds it in a library. |
| 18       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 20       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 26       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Name_File:`                                              | A name for the memory that follows. In the code, `Name_File` is the address of its first byte, and `[Name_File]` is what lies there. |
| 28       | `db "score.dat", 0`                                       | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 29       | `Mode_Write:`                                             | A name for the memory that follows. In the code, `Mode_Write` is the address of its first byte, and `[Mode_Write]` is what lies there. |
| 30       | `db "wb", 0`                                              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Mode_Read:`                                              | A name for the memory that follows. In the code, `Mode_Read` is the address of its first byte, and `[Mode_Read]` is what lies there. |
| 32       | `db "rb", 0`                                              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `Score:`                                                  | A name for the memory that follows. In the code, `Score` is the address of its first byte, and `[Score]` is what lies there. |
| 34       | `dd 4250`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 35       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 36       | `db "%d bytes read, score %d", 10, 0`                     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `Text_No:`                                                | A name for the memory that follows. In the code, `Text_No` is the address of its first byte, and `[Text_No]` is what lies there. |
| 38       | `db "There is no such file.", 10, 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 44       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 54       | `main:`                                                   | The function `main` begins here. What it does: Writes, closes, opens and reads. |
| 55       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 56       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 57       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 59       | `lea rdi, [Name_File]`                                    | It works out the address of `Name_File` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `lea rsi, [Mode_Write]`                                   | It works out the address of `Mode_Write` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `call fopen wrt ..plt`                                    | It calls the function `fopen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fopen`. When `fopen` is done, its `ret` comes back to the next line. What `fopen` does: opens a file. The words `wrt ..plt` let the linker find it in a library. |
| 62       | `cmp rax, 0`                                              | It compares the number in `rax` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 63       | `je .main_No_File`                                        | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_No_File`. If no, it simply goes on with the next line. |
| 64       | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 65       | `lea rdi, [Score]`                                        | It works out the address of `Score` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `mov esi, 4`                                              | It puts the number 4 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 67       | `mov edx, 1`                                              | It puts the number 1 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 68       | `mov rcx, rbx`                                            | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 69       | `call fwrite wrt ..plt`                                   | It calls the function `fwrite`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fwrite`. When `fwrite` is done, its `ret` comes back to the next line. What `fwrite` does: writes bytes into a file. The words `wrt ..plt` let the linker find it in a library. |
| 70       | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 71       | `call fclose wrt ..plt`                                   | It calls the function `fclose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fclose`. When `fclose` is done, its `ret` comes back to the next line. What `fclose` does: closes a file. The words `wrt ..plt` let the linker find it in a library. |
| 72       | `mov dword [Score], 0`                                    | It copies the number 0 into the memory at the place that is called `Score` (4 bytes). The old number there is gone. No flag changes. |
| 73       | `.main_Read:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Read`. |
| 74       | `lea rdi, [Name_File]`                                    | It works out the address of `Name_File` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 75       | `lea rsi, [Mode_Read]`                                    | It works out the address of `Mode_Read` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 76       | `call fopen wrt ..plt`                                    | It calls the function `fopen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fopen`. When `fopen` is done, its `ret` comes back to the next line. What `fopen` does: opens a file. The words `wrt ..plt` let the linker find it in a library. |
| 77       | `cmp rax, 0`                                              | It compares the number in `rax` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 78       | `je .main_No_File`                                        | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_No_File`. If no, it simply goes on with the next line. |
| 79       | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 80       | `lea rdi, [Score]`                                        | It works out the address of `Score` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `mov esi, 1`                                              | It puts the number 1 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 82       | `mov edx, 4`                                              | It puts the number 4 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 83       | `mov rcx, rbx`                                            | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 84       | `call fread wrt ..plt`                                    | It calls the function `fread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fread`. When `fread` is done, its `ret` comes back to the next line. What `fread` does: reads bytes from a file. The words `wrt ..plt` let the linker find it in a library. |
| 85       | `mov r12d, eax`                                           | It copies the number in `eax` into `r12d`. `eax` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 86       | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 87       | `call fclose wrt ..plt`                                   | It calls the function `fclose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fclose`. When `fclose` is done, its `ret` comes back to the next line. What `fclose` does: closes a file. The words `wrt ..plt` let the linker find it in a library. |
| 88       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 89       | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 90       | `mov edx, [Score]`                                        | It goes to the memory at the place that is called `Score`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 91       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 92       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 93       | `jmp .main_Pop_Registers`                                 | It jumps to `.main_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 94       | `.main_No_File:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_No_File`. |
| 95       | `lea rdi, [Text_No]`                                      | It works out the address of `Text_No` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 96       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 97       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 98       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 99       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 100      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 101      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 102      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 103      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 109      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `write` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK054
$ nasm -f elf64 write.asm
$ gcc write.o -o write
$ gdb -q ./write
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555180 in main ()
(gdb) x/i $rip
=> 0x555555555180 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 54 write
```

#### Step 1 of 46, line 56: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555180 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da0     93824992247200         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555555181     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
0x7fffffffe8b0:    0x00007fffffffe8f0    0x00007ffff7fe2d46
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe888` becomes `0x7fffffffe880`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe888` and is now `0x7fffffffe880`. `rip` was `0x555555555180` and is now `0x555555555181`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe880`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 46, line 57: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555181 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da0     93824992247200         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x555555555183     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
0x7fffffffe8a8:    0x0000555555555180    0x00007fffffffe8f0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe880` becomes `0x7fffffffe878`. Then the number `0x7fffffffe9b8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe880` and is now `0x7fffffffe878`. `rip` was `0x555555555181` and is now `0x555555555183`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe878`, holds `b8 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe9b8`.

#### Step 3 of 46, line 58: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555183 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da0     93824992247200         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555187     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** `rsp` held `0x7fffffffe878`. The processor calculates 0x7fffffffe878 − 8 = 0x7fffffffe870 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe870`. `rip` was `0x555555555183` and is now `0x555555555187`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 46, line 59: `lea rdi, [Name_File]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555555187 <main+7>:    lea    rdi,[rip+0x2e82]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da0     93824992247200         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x55555555518e     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Name_File`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555187` and is now `0x55555555518e`. The instruction is 7 bytes long (`48 8d 3d 82 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 46, line 60: `lea rsi, [Mode_Write]`

*load address of the way*

```text
(gdb) x/i $rip
=> 0x55555555518e <main+14>:    lea    rsi,[rip+0x2e85]        # 0x55555555801a
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da0     93824992247200         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x55555555801a     93824992247834         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555195     <main+21>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801a` goes into `rsi`. This is the address of `Mode_Write`.
- **Registers:**  `rsi` was `0x7fffffffe9b8` and is now `0x55555555801a`. `rip` was `0x55555555518e` and is now `0x555555555195`. The instruction is 7 bytes long (`48 8d 35 85 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 46, line 61: `call fopen wrt ..plt`

*open the file*

```text
(gdb) x/i $rip
=> 0x555555555195 <main+21>:    call   0x555555555060 <fopen@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559010     93824992251920       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1b6              438                    ss     0x2b               43
* rcx 0x3                3                    * r11 0x202              514                    ds     0x0                0
* rdx 0x4                4                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x55555555519a     <main+26>           gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It calls a function that we did not write: `fopen wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559010`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555559010`. `rcx` was `0x555555557da0` and is now `0x3`. `rdx` was `0x7fffffffe9c8` and is now `0x4`. `rsi` was `0x55555555801a` and is now `0x2c`. `rdi` was `0x555555558010` and is now `0x55555555801c`. `r8` was `0x7ffff7e12680` and is now `0x0`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1b6`. `r11` was `0x203` and is now `0x202`. `rip` was `0x555555555195` and is now `0x55555555519a`. The instruction is 5 bytes long (`e8 c6 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 46, line 62: `cmp rax, 0`

*did it work?*

```text
(gdb) x/i $rip
=> 0x55555555519a <main+26>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x55555555519e     <main+30>           gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** `cmp` compares `rax`, which holds `0x555555559010`, with the number `0`. Secretly it subtracts: 0x555555559010 − 0 = 0x555555559010. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555519a` and is now `0x55555555519e`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 46, line 63: `je .main_No_File`

*no, say it*

```text
(gdb) x/i $rip
=> 0x55555555519e <main+30>:    je     0x55555555522b <main.main_No_File>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551a4     <main+36>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555519e` and is now `0x5555555551a4`. The instruction is 6 bytes long (`0f 84 87 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 46, line 64: `mov rbx, rax`

*keep the file*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <main+36>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
* rbx 0x555555559010     93824992251920         r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551a7     <main+39>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x555555559010`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x555555559010`. `rip` was `0x5555555551a4` and is now `0x5555555551a7`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 46, line 65: `lea rdi, [Score]`

*place 1: address in memory*

```text
(gdb) x/i $rip
=> 0x5555555551a7 <main+39>:    lea    rdi,[rip+0x2e72]        # 0x555555558020
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551ae     <main+46>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558020` goes into `rdi`. This is the address of `Score`.
- **Registers:**  `rdi` was `0x55555555801c` and is now `0x555555558020`. `rip` was `0x5555555551a7` and is now `0x5555555551ae`. The instruction is 7 bytes long (`48 8d 3d 72 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 46, line 66: `mov esi, 4`

*place 2: bytes of one thing*

```text
(gdb) x/i $rip
=> 0x5555555551ae <main+46>:    mov    esi,0x4
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551b3     <main+51>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It puts the number `4` into `esi`. That fills 4 bytes. Before, `esi` held 44 (in hex `0x2c`). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2c` and is now `0x4`. `rip` was `0x5555555551ae` and is now `0x5555555551b3`. The instruction is 5 bytes long (`be 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 46, line 67: `mov edx, 1`

*place 3: how many things*

```text
(gdb) x/i $rip
=> 0x5555555551b3 <main+51>:    mov    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551b8     <main+56>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It puts the number `1` into `edx`. That fills 4 bytes. Before, `edx` held `4`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x4` and is now `0x1`. `rip` was `0x5555555551b3` and is now `0x5555555551b8`. The instruction is 5 bytes long (`ba 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 46, line 68: `mov rcx, rbx`

*place 4: the file*

```text
(gdb) x/i $rip
=> 0x5555555551b8 <main+56>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1b6              438                    ss     0x2b               43
* rcx 0x555555559010     93824992251920         r11 0x202              514                    ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551bb     <main+59>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is `0x555555559010`. Before, `rcx` held `3`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x3` and is now `0x555555559010`. `rip` was `0x5555555551b8` and is now `0x5555555551bb`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 46, line 69: `call fwrite wrt ..plt`

*write the number*

```text
(gdb) x/i $rip
=> 0x5555555551bb <main+59>:    call   0x555555555070 <fwrite@plt>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x555555559010     93824992251920       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x1                1                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x5555555590f0     93824992252144         r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x5555555590f0     93824992252144         r13 0x1                1                      fs     0x0                0
* rdi 0x5555555591f4     93824992252404         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551c0     <main+64>           gs_base 0x0                0
* r8  0x4                4                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It calls a function that we did not write: `fwrite wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555559010` and is now `0x1`. `rcx` was `0x555555559010` and is now `0x1`. `rdx` was `0x1` and is now `0x5555555590f0`. `rsi` was `0x4` and is now `0x5555555590f0`. `rdi` was `0x555555558020` and is now `0x5555555591f4`. `r8` was `0x0` and is now `0x4`. `r9` was `0x0` and is now `0x1`. `r10` was `0x1b6` and is now `0x1010`. `r11` was `0x202` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551bb` and is now `0x5555555551c0`. The instruction is 5 bytes long (`e8 b0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 46, line 70: `mov rdi, rbx`

*load the file*

```text
(gdb) x/i $rip
=> 0x5555555551c0 <main+64>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x1                1                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x5555555590f0     93824992252144         r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x5555555590f0     93824992252144         r13 0x1                1                      fs     0x0                0
* rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551c3     <main+67>           gs_base 0x0                0
  r8  0x4                4                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x555555559010`. Before, `rdi` held `0x5555555591f4`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x5555555591f4` and is now `0x555555559010`. `rip` was `0x5555555551c0` and is now `0x5555555551c3`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 46, line 71: `call fclose wrt ..plt`

*close it*

```text
(gdb) x/i $rip
=> 0x5555555551c3 <main+67>:    call   0x555555555040 <fclose@plt>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x16a0ecbba3a56aa8 1630563355756685992    cs     0x33               51
  rbx 0x555555559010     93824992251920       * r10 0x1e1              481                    ss     0x2b               43
* rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x5555555591f0     93824992252400         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551c8     <main+72>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It calls a function that we did not write: `fclose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x1` and is now `0x555555559`. `rdx` was `0x5555555590f0` and is now `0xf`. `rsi` was `0x5555555590f0` and is now `0x5555555591f0`. `r8` was `0x4` and is now `0x1e0`. `r9` was `0x1` and is now `0x16a0ecbba3a56aa8`. `r10` was `0x1010` and is now `0x1e1`. `rip` was `0x5555555551c3` and is now `0x5555555551c8`. The instruction is 5 bytes long (`e8 78 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 46, line 72: `mov dword [Score], 0`

*forget the number*

```text
(gdb) x/i $rip
=> 0x5555555551c8 <main+72>:    mov    DWORD PTR [rip+0x2e4e],0x0        # 0x555555558020
(gdb) x/4xb 0x555555558020
0x555555558020:    0x9a    0x10    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x16a0ecbba3a56aa8 1630563355756685992    cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x5555555591f0     93824992252400         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551d2     <main.main_Read>    gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
(gdb) x/4xb 0x555555558020
0x555555558020:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558020`. That is the place that we call `Score`. It puts the number `0` into the memory at `[Score]`. That fills 4 bytes. Before, the memory at `[Score]` held 4250 (in hex `0x109a`). That old number is gone now.
- **Registers:**  `rip` was `0x5555555551c8` and is now `0x5555555551d2`. The instruction is 10 bytes long (`c7 05 4e 2e 00 00 00 00 00 00`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558020` (`Score`) were `9a 10 00 00` and are now `00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 18 of 46, line 74: `lea rdi, [Name_File]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x5555555551d2 <main.main_Read>:    lea    rdi,[rip+0x2e37]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x16a0ecbba3a56aa8 1630563355756685992    cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x5555555591f0     93824992252400         r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551d9     <main.main_Read+7>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Name_File`.
- **Registers:**  `rdi` was `0x555555559010` and is now `0x555555558010`. `rip` was `0x5555555551d2` and is now `0x5555555551d9`. The instruction is 7 bytes long (`48 8d 3d 37 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 46, line 75: `lea rsi, [Mode_Read]`

*load address of the way*

```text
(gdb) x/i $rip
=> 0x5555555551d9 <main.main_Read+7>:    lea    rsi,[rip+0x2e3d]        # 0x55555555801d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x16a0ecbba3a56aa8 1630563355756685992    cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x55555555801d     93824992247837         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551e0     <main.main_Read+14>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801d` goes into `rsi`. This is the address of `Mode_Read`.
- **Registers:**  `rsi` was `0x5555555591f0` and is now `0x55555555801d`. `rip` was `0x5555555551d9` and is now `0x5555555551e0`. The instruction is 7 bytes long (`48 8d 35 3d 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 46, line 76: `call fopen wrt ..plt`

*open the file*

```text
(gdb) x/i $rip
=> 0x5555555551e0 <main.main_Read+14>:    call   0x555555555060 <fopen@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559010     93824992251920       * r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920       * r10 0x0                0                      ss     0x2b               43
* rcx 0x3                3                    * r11 0x202              514                    ds     0x0                0
* rdx 0x8                8                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801f     93824992247839         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551e5     <main.main_Read+19>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It calls a function that we did not write: `fopen wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559010`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555559010`. `rcx` was `0x555555559` and is now `0x3`. `rdx` was `0xf` and is now `0x8`. `rsi` was `0x55555555801d` and is now `0x2c`. `rdi` was `0x555555558010` and is now `0x55555555801f`. `r8` was `0x1e0` and is now `0x0`. `r9` was `0x16a0ecbba3a56aa8` and is now `0x0`. `r10` was `0x1e1` and is now `0x0`. `r11` was `0x7ffff7e12ac0` and is now `0x202`. `rip` was `0x5555555551e0` and is now `0x5555555551e5`. The instruction is 5 bytes long (`e8 7b fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 46, line 77: `cmp rax, 0`

*did it work?*

```text
(gdb) x/i $rip
=> 0x5555555551e5 <main.main_Read+19>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801f     93824992247839         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551e9     <main.main_Read+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** `cmp` compares `rax`, which holds `0x555555559010`, with the number `0`. Secretly it subtracts: 0x555555559010 − 0 = 0x555555559010. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551e5` and is now `0x5555555551e9`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 46, line 78: `je .main_No_File`

*no, say it*

```text
(gdb) x/i $rip
=> 0x5555555551e9 <main.main_Read+23>:    je     0x55555555522b <main.main_No_File>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801f     93824992247839         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551eb     <main.main_Read+25>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551e9` and is now `0x5555555551eb`. The instruction is 2 bytes long (`74 40`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 46, line 79: `mov rbx, rax`

*keep the file*

```text
(gdb) x/i $rip
=> 0x5555555551eb <main.main_Read+25>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801f     93824992247839         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551ee     <main.main_Read+28>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x555555559010`. The same number was already there, so nothing looks different, but the copy did happen. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551eb` and is now `0x5555555551ee`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 46, line 80: `lea rdi, [Score]`

*place 1: address in memory*

```text
(gdb) x/i $rip
=> 0x5555555551ee <main.main_Read+28>:    lea    rdi,[rip+0x2e2b]        # 0x555555558020
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551f5     <main.main_Read+35>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558020` goes into `rdi`. This is the address of `Score`.
- **Registers:**  `rdi` was `0x55555555801f` and is now `0x555555558020`. `rip` was `0x5555555551ee` and is now `0x5555555551f5`. The instruction is 7 bytes long (`48 8d 3d 2b 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 46, line 81: `mov esi, 1`

*place 2: bytes of one thing*

```text
(gdb) x/i $rip
=> 0x5555555551f5 <main.main_Read+35>:    mov    esi,0x1
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551fa     <main.main_Read+40>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It puts the number `1` into `esi`. That fills 4 bytes. Before, `esi` held 44 (in hex `0x2c`). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2c` and is now `0x1`. `rip` was `0x5555555551f5` and is now `0x5555555551fa`. The instruction is 5 bytes long (`be 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 46, line 82: `mov edx, 4`

*place 3: how many things*

```text
(gdb) x/i $rip
=> 0x5555555551fa <main.main_Read+40>:    mov    edx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
* rdx 0x4                4                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551ff     <main.main_Read+45>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It puts the number `4` into `edx`. That fills 4 bytes. Before, `edx` held `8`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x8` and is now `0x4`. `rip` was `0x5555555551fa` and is now `0x5555555551ff`. The instruction is 5 bytes long (`ba 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 46, line 83: `mov rcx, rbx`

*place 4: the file*

```text
(gdb) x/i $rip
=> 0x5555555551ff <main.main_Read+45>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
* rcx 0x555555559010     93824992251920         r11 0x202              514                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555202     <main.main_Read+48>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is `0x555555559010`. Before, `rcx` held `3`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x3` and is now `0x555555559010`. `rip` was `0x5555555551ff` and is now `0x555555555202`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 46, line 84: `call fread wrt ..plt`

*read four bytes*

```text
(gdb) x/i $rip
=> 0x555555555202 <main.main_Read+48>:    call   0x555555555030 <fread@plt>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
* rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
* rdx 0x5555555590f0     93824992252144         r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x109a             4250                   r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555207     <main.main_Read+53>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It calls a function that we did not write: `fread wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555559010` and is now `0x4`. `rcx` was `0x555555559010` and is now `0x5555555590f0`. `rdx` was `0x4` and is now `0x5555555590f0`. `rsi` was `0x1` and is now `0x109a`. `rip` was `0x555555555202` and is now `0x555555555207`. The instruction is 5 bytes long (`e8 29 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 46, line 85: `mov r12d, eax`

*keep how many it were*

```text
(gdb) x/i $rip
=> 0x555555555207 <main.main_Read+53>:    mov    r12d,eax
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
  rdx 0x5555555590f0     93824992252144       * r12 0x4                4                      es     0x0                0
  rsi 0x109a             4250                   r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x55555555520a     <main.main_Read+56>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It copies 4 bytes from `eax` into `r12d`. The number is `4`. Before, `r12d` held `0xffffe9b8` (with a sign that is -5704). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffe9b8` and is now `0x4`. `rip` was `0x555555555207` and is now `0x55555555520a`. The instruction is 3 bytes long (`41 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 46, line 86: `mov rdi, rbx`

*load the file*

```text
(gdb) x/i $rip
=> 0x55555555520a <main.main_Read+56>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
  rdx 0x5555555590f0     93824992252144         r12 0x4                4                      es     0x0                0
  rsi 0x109a             4250                   r13 0x1                1                      fs     0x0                0
* rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x55555555520d     <main.main_Read+59>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x555555559010`. Before, `rdi` held `0x555555558020`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x555555558020` and is now `0x555555559010`. `rip` was `0x55555555520a` and is now `0x55555555520d`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 46, line 87: `call fclose wrt ..plt`

*close it*

```text
(gdb) x/i $rip
=> 0x55555555520d <main.main_Read+59>:    call   0x555555555040 <fclose@plt>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x16a0ecbba3a56aa8 1630563355756685992    cs     0x33               51
  rbx 0x555555559010     93824992251920       * r10 0x1e1              481                    ss     0x2b               43
* rcx 0x555555559        22906492249          * r11 0x297              663                    ds     0x0                0
* rdx 0xf                15                     r12 0x4                4                      es     0x0                0
* rsi 0x5555555591f0     93824992252400         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555212     <main.main_Read+64>   gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It calls a function that we did not write: `fclose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x4` and is now `0x0`. `rcx` was `0x5555555590f0` and is now `0x555555559`. `rdx` was `0x5555555590f0` and is now `0xf`. `rsi` was `0x109a` and is now `0x5555555591f0`. `r8` was `0x0` and is now `0x1e0`. `r9` was `0x0` and is now `0x16a0ecbba3a56aa8`. `r10` was `0x0` and is now `0x1e1`. `r11` was `0x202` and is now `0x297`. `rip` was `0x55555555520d` and is now `0x555555555212`. The instruction is 5 bytes long (`e8 2e fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 46, line 88: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555212 <main.main_Read+64>:    lea    rdi,[rip+0x2e0b]        # 0x555555558024
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x16a0ecbba3a56aa8 1630563355756685992    cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x297              663                    ds     0x0                0
  rdx 0xf                15                     r12 0x4                4                      es     0x0                0
  rsi 0x5555555591f0     93824992252400         r13 0x1                1                      fs     0x0                0
* rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555219     <main.main_Read+71>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558024` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555559010` and is now `0x555555558024`. `rip` was `0x555555555212` and is now `0x555555555219`. The instruction is 7 bytes long (`48 8d 3d 0b 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 46, line 89: `mov esi, r12d`

*load the count*

```text
(gdb) x/i $rip
=> 0x555555555219 <main.main_Read+71>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x16a0ecbba3a56aa8 1630563355756685992    cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x297              663                    ds     0x0                0
  rdx 0xf                15                     r12 0x4                4                      es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x55555555521c     <main.main_Read+74>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `4`. Before, `esi` held `0x555591f0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x5555555591f0` and is now `0x4`. `rip` was `0x555555555219` and is now `0x55555555521c`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 46, line 90: `mov edx, [Score]`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555521c <main.main_Read+74>:    mov    edx,DWORD PTR [rip+0x2dfe]        # 0x555555558020
(gdb) x/4xb 0x555555558020
0x555555558020:    0x9a    0x10    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x16a0ecbba3a56aa8 1630563355756685992    cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x297              663                    ds     0x0                0
* rdx 0x109a             4250                   r12 0x4                4                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555222     <main.main_Read+80>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
(gdb) x/4xb 0x555555558020
0x555555558020:    0x9a    0x10    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558020`. That is the place that we call `Score`. It copies 4 bytes from the memory at `[Score]` into `edx`. The number is 4250 (in hex `0x109a`). Before, `edx` held 15 (in hex `0xf`). That old number is gone now. The memory at `[Score]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0xf` and is now `0x109a`. `rip` was `0x55555555521c` and is now `0x555555555222`. The instruction is 6 bytes long (`8b 15 fe 2d 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Score`): `9a 10 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 4250 (in hex `0x109a`).

#### Step 35 of 46, line 91: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555222 <main.main_Read+80>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x16a0ecbba3a56aa8 1630563355756685992    cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x297              663                    ds     0x0                0
  rdx 0x109a             4250                   r12 0x4                4                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555224     <main.main_Read+82>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555222` and is now `0x555555555224`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 46, line 92: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555224 <main.main_Read+82>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x19               25                   * r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555229     <main.main_Read+87>   gs_base 0x0                0
* r8  0x19               25                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 25 (in hex `0x19`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x19`. `rcx` was `0x555555559` and is now `0x0`. `rdx` was `0x109a` and is now `0x0`. `rsi` was `0x4` and is now `0x7fffffffe6c0`. `rdi` was `0x555555558024` and is now `0x7fffffffe690`. `r8` was `0x1e0` and is now `0x19`. `r9` was `0x16a0ecbba3a56aa8` and is now `0x0`. `r10` was `0x1e1` and is now `0x1010`. `r11` was `0x297` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555224` and is now `0x555555555229`. The instruction is 5 bytes long (`e8 27 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 46, line 93: `jmp .main_Pop_Registers`

*done*

```text
(gdb) x/i $rip
=> 0x555555555229 <main.main_Read+87>:    jmp    0x555555555239 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555239     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x19               25                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** This jump asks nothing. It always goes to `.main_Pop_Registers`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555229` and is now `0x555555555239`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 46, line 99: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555239 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x55555555523b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x19               25                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 25 (in hex `0x19`).
- **Registers:**  `rax` was `0x19` and is now `0x0`. `rip` was `0x555555555239` and is now `0x55555555523b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 46, line 100: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555523b <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x55555555523f     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x19               25                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
0x7fffffffe8a8:    0x0000555555555180    0x00007fffffffe8f0
```

- **What:** `rsp` held `0x7fffffffe870`. The processor calculates 0x7fffffffe870 + 8 = 0x7fffffffe878 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe870` and is now `0x7fffffffe878`. `rip` was `0x55555555523b` and is now `0x55555555523f`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 40 of 46, line 101: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555523f <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555555241     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x19               25                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
0x7fffffffe8b0:    0x00007fffffffe8f0    0x00007ffff7fe2d46
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe9b8`. Then `rsp` becomes 8 larger: `0x7fffffffe878` becomes `0x7fffffffe880`.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe880`. `r12` was `0x4` and is now `0x7fffffffe9b8`. `rip` was `0x55555555523f` and is now `0x555555555241`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe878`. There stood `b8 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 41 of 46, line 102: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555241 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe888     0x7fffffffe888       * rip    0x555555555242     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x19               25                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
0x7fffffffe8a8:    0x0000555555555180    0x00007fffffffe8f0
0x7fffffffe8b8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe880` becomes `0x7fffffffe888`.
- **Registers:**  `rbx` was `0x555555559010` and is now `0x0`. `rsp` was `0x7fffffffe880` and is now `0x7fffffffe888`. `rip` was `0x555555555241` and is now `0x555555555242`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe880`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 42 of 46, line 103: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555242 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x19               25                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
0x7fffffffe8b0:    0x00007fffffffe8f0    0x00007ffff7fe2d46
0x7fffffffe8c0:    0x0000000000000000    0x421df0d3fa20e913
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe888` and is now `0x7fffffffe890`. `rip` was `0x555555555242` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe888`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+30
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 43 of 46, line 63: `je .main_No_File`

*no, say it*

```text
(gdb) x/i $rip
=> 0x55555555519e <main+30>:    je     0x55555555522b <main.main_No_File>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x55555555522b     <main.main_No_File>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_No_File`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555519e` and is now `0x55555555522b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 46, line 95: `lea rdi, [Text_No]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555522b <main.main_No_File>:    lea    rdi,[rip+0x2e0b]        # 0x55555555803d
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
* rdi 0x55555555803d     93824992247869         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555232     <main.main_No_File+…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803d` goes into `rdi`. This is the address of `Text_No`.
- **Registers:**  `rdi` was `0x55555555801c` and is now `0x55555555803d`. `rip` was `0x55555555522b` and is now `0x555555555232`. The instruction is 7 bytes long (`48 8d 3d 0b 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 46, line 96: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555232 <main.main_No_File+7>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803d     93824992247869         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555234     <main.main_No_File+…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55559010`.
- **Registers:**  `rax` was `0x555555559010` and is now `0x0`. `rip` was `0x555555555232` and is now `0x555555555234`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 46, line 97: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555234 <main.main_No_File+9>:    call   0x555555555050 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x555555555239
(gdb) continue
(gdb) info registers
* rax 0x17               23                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557da0     93824992247200         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555239     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x17               23                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x0000555555555180
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 23 (in hex `0x17`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x17`. `rcx` was `0x3` and is now `0x0`. `rdx` was `0x4` and is now `0x0`. `rsi` was `0x2c` and is now `0x7fffffffe6c0`. `rdi` was `0x55555555803d` and is now `0x7fffffffe690`. `r8` was `0x0` and is now `0x17`. `r10` was `0x1b6` and is now `0x1010`. `r11` was `0x202` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555234` and is now `0x555555555239`. The instruction is 5 bytes long (`e8 17 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

---

## `direct.asm`: the source code

```nasm
;
; FILE: direct.asm
;
; DESCRIPTION:
; Writes a file without the C library.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

OPEN                          equ 2                             ; system call: open a file
WRITE                         equ 1                             ; system call: write bytes
CLOSE                         equ 3                             ; system call: close a file
WRITE_NEW                     equ 0o1101                        ; write, make it, begin empty
RIGHTS                        equ 0o644                         ; we may write, others may read

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "direct.txt", 0                                     ; name of the file
Line:
  db        "written by hand", 10                               ; bytes for the file
Line_End:
Text:
  db        "%d bytes written", 10, 0                           ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks the system to open, write and close.
;
; @details These are the calls behind fopen, fwrite and fclose.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
.main_Open:
  mov       eax, OPEN                                           ; number of the system call
  lea       rdi, [Name_File]                                    ; place 1: address of the name
  mov       esi, WRITE_NEW                                      ; place 2: write, begin empty
  mov       edx, RIGHTS                                         ; place 3: who may use the file
  syscall                                                       ; open it
  mov       rbx, rax                                            ; keep the number of the file
.main_Write:
  mov       eax, WRITE                                          ; number of the system call
  mov       edi, ebx                                            ; place 1: the file
  lea       rsi, [Line]                                         ; place 2: address of the bytes
  mov       edx, Line_End-Line                                  ; place 3: how many
  syscall                                                       ; write them
  mov       r12d, eax                                           ; keep the count
.main_Close:
  mov       eax, CLOSE                                          ; number of the system call
  mov       edi, ebx                                            ; load the file
  syscall                                                       ; close it
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, r12d                                           ; load the count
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
| 18       | `OPEN equ 2`                                              | It gives a number a name: `OPEN` means `2` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `WRITE equ 1`                                             | It gives a number a name: `WRITE` means `1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `CLOSE equ 3`                                             | It gives a number a name: `CLOSE` means `3` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 21       | `WRITE_NEW equ 0o1101`                                    | It gives a number a name: `WRITE_NEW` means `0o1101` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `RIGHTS equ 0o644`                                        | It gives a number a name: `RIGHTS` means `0o644` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `Name_File:`                                              | A name for the memory that follows. In the code, `Name_File` is the address of its first byte, and `[Name_File]` is what lies there. |
| 30       | `db "direct.txt", 0`                                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Line:`                                                   | A name for the memory that follows. In the code, `Line` is the address of its first byte, and `[Line]` is what lies there. |
| 32       | `db "written by hand", 10`                                | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. |
| 33       | `Line_End:`                                               | A name for the memory that follows. In the code, `Line_End` is the address of its first byte, and `[Line_End]` is what lies there. |
| 34       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 35       | `db "%d bytes written", 10, 0`                            | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 41       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 51       | `main:`                                                   | The function `main` begins here. What it does: Asks the system to open, write and close. |
| 52       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 53       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 54       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 55       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 56       | `.main_Open:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Open`. |
| 57       | `mov eax, OPEN`                                           | It puts the number `OPEN` (that is 2) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 58       | `lea rdi, [Name_File]`                                    | It works out the address of `Name_File` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 59       | `mov esi, WRITE_NEW`                                      | It puts the number `WRITE_NEW` (that is 0o1101) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 60       | `mov edx, RIGHTS`                                         | It puts the number `RIGHTS` (that is 0o644) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 61       | `syscall`                                                 | It asks the Linux kernel for a service. `rax` says which one, and `rdi`, `rsi`, `rdx`, `r10`, `r8` and `r9` hold the parameters. The answer comes back in `rax`. `rcx` and `r11` are destroyed. |
| 62       | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 63       | `.main_Write:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Write`. |
| 64       | `mov eax, WRITE`                                          | It puts the number `WRITE` (that is 1) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 65       | `mov edi, ebx`                                            | It copies the number in `ebx` into `edi`. `ebx` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 66       | `lea rsi, [Line]`                                         | It works out the address of `Line` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `mov edx, Line_End-Line`                                  | It puts the number `Line_End-Line` into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 68       | `syscall`                                                 | It asks the Linux kernel for a service. `rax` says which one, and `rdi`, `rsi`, `rdx`, `r10`, `r8` and `r9` hold the parameters. The answer comes back in `rax`. `rcx` and `r11` are destroyed. |
| 69       | `mov r12d, eax`                                           | It copies the number in `eax` into `r12d`. `eax` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 70       | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 71       | `mov eax, CLOSE`                                          | It puts the number `CLOSE` (that is 3) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 72       | `mov edi, ebx`                                            | It copies the number in `ebx` into `edi`. `ebx` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 73       | `syscall`                                                 | It asks the Linux kernel for a service. `rax` says which one, and `rdi`, `rsi`, `rdx`, `r10`, `r8` and `r9` hold the parameters. The answer comes back in `rax`. `rcx` and `r11` are destroyed. |
| 74       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 75       | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 76       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 77       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 78       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 79       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 80       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 81       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 82       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 83       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 89       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `direct` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK054
$ nasm -f elf64 direct.asm
$ gcc direct.o -o direct
$ gdb -q ./direct
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 54 direct
```

#### Step 1 of 27, line 53: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555141     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 27, line 54: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555141 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555143     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555140    0x00007fffffffea20
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeae8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `e8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeae8`.

#### Step 3 of 27, line 55: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555143 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555147     <main.main_Open>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555143` and is now `0x555555555147`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 27, line 57: `mov eax, OPEN`

*number of the system call*

```text
(gdb) x/i $rip
=> 0x555555555147 <main.main_Open>:    mov    eax,0x2
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555514c     <main.main_Open+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It puts the number `2` into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x2`. `rip` was `0x555555555147` and is now `0x55555555514c`. The instruction is 5 bytes long (`b8 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 27, line 58: `lea rdi, [Name_File]`

*place 1: address of the name*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Open+5>:    lea    rdi,[rip+0x2ebd]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555153     <main.main_Open+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Name_File`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x55555555514c` and is now `0x555555555153`. The instruction is 7 bytes long (`48 8d 3d bd 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 27, line 59: `mov esi, WRITE_NEW`

*place 2: write, begin empty*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Open+12>:    mov    esi,0x241
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x241              577                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555158     <main.main_Open+17>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It puts the number 577 (in hex `0x241`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x241`. `rip` was `0x555555555153` and is now `0x555555555158`. The instruction is 5 bytes long (`be 41 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 27, line 60: `mov edx, RIGHTS`

*place 3: who may use the file*

```text
(gdb) x/i $rip
=> 0x555555555158 <main.main_Open+17>:    mov    edx,0x1a4
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x1a4              420                    r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x241              577                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515d     <main.main_Open+22>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It puts the number 420 (in hex `0x1a4`) into `edx`. That fills 4 bytes. Before, `edx` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeaf8` and is now `0x1a4`. `rip` was `0x555555555158` and is now `0x55555555515d`. The instruction is 5 bytes long (`ba a4 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 27, line 61: `syscall`

*open it*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Open+22>:    syscall
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x55555555515f     93824992235871       * r11 0x306              774                    ds     0x0                0
  rdx 0x1a4              420                    r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x241              577                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515f     <main.main_Open+24>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It calls Linux itself, without any library. `rax` says which service we want: 2 is `open`, and it opens a file. The values stand in `rdi`, `rsi`, `rdx`, `r10`, `r8` and `r9`. When Linux comes back, `rax` holds the answer: `3`. `rcx` and `r11` were used by the processor itself: they hold the way back and the flags.
- **Registers:**  `rax` was `0x2` and is now `0x3`. `rcx` was `0x555555557dc0` and is now `0x55555555515f`. `r11` was `0x203` and is now `0x306`. `rip` was `0x55555555515d` and is now `0x55555555515f`. The instruction is 2 bytes long (`0f 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 27, line 62: `mov rbx, rax`

*keep the number of the file*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Open+24>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x55555555515f     93824992235871         r11 0x306              774                    ds     0x0                0
  rdx 0x1a4              420                    r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x241              577                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555162     <main.main_Write>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `3`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x3`. `rip` was `0x55555555515f` and is now `0x555555555162`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 27, line 64: `mov eax, WRITE`

*number of the system call*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Write>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x55555555515f     93824992235871         r11 0x306              774                    ds     0x0                0
  rdx 0x1a4              420                    r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x241              577                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555167     <main.main_Write+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `3`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x3` and is now `0x1`. `rip` was `0x555555555162` and is now `0x555555555167`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 27, line 65: `mov edi, ebx`

*place 1: the file*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Write+5>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x55555555515f     93824992235871         r11 0x306              774                    ds     0x0                0
  rdx 0x1a4              420                    r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x241              577                    r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555169     <main.main_Write+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `3`. Before, `edi` held `0x55558010`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555558010` and is now `0x3`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 27, line 66: `lea rsi, [Line]`

*place 2: address of the bytes*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Write+7>:    lea    rsi,[rip+0x2eab]        # 0x55555555801b
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x55555555515f     93824992235871         r11 0x306              774                    ds     0x0                0
  rdx 0x1a4              420                    r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x55555555801b     93824992247835         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555170     <main.main_Write+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801b` goes into `rsi`. This is the address of `Line`.
- **Registers:**  `rsi` was `0x241` and is now `0x55555555801b`. `rip` was `0x555555555169` and is now `0x555555555170`. The instruction is 7 bytes long (`48 8d 35 ab 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 27, line 67: `mov edx, Line_End-Line`

*place 3: how many*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Write+14>:    mov    edx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x55555555515f     93824992235871         r11 0x306              774                    ds     0x0                0
* rdx 0x10               16                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555801b     93824992247835         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555175     <main.main_Write+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `edx`. That fills 4 bytes. Before, `edx` held 420 (in hex `0x1a4`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x1a4` and is now `0x10`. `rip` was `0x555555555170` and is now `0x555555555175`. The instruction is 5 bytes long (`ba 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 27, line 68: `syscall`

*write them*

```text
(gdb) x/i $rip
=> 0x555555555175 <main.main_Write+19>:    syscall
(gdb) stepi
(gdb) info registers
* rax 0x10               16                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555555555177     93824992235895         r11 0x306              774                    ds     0x0                0
  rdx 0x10               16                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555801b     93824992247835         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555177     <main.main_Write+21>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It calls Linux itself, without any library. `rax` says which service we want: 1 is `write`, and it writes bytes to a file or the terminal. The values stand in `rdi`, `rsi`, `rdx`, `r10`, `r8` and `r9`. When Linux comes back, `rax` holds the answer: 16 (in hex `0x10`). `rcx` and `r11` were used by the processor itself: they hold the way back and the flags.
- **Registers:**  `rax` was `0x1` and is now `0x10`. `rcx` was `0x55555555515f` and is now `0x555555555177`. `rip` was `0x555555555175` and is now `0x555555555177`. The instruction is 2 bytes long (`0f 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 27, line 69: `mov r12d, eax`

*keep the count*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Write+21>:    mov    r12d,eax
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555555177     93824992235895         r11 0x306              774                    ds     0x0                0
  rdx 0x10               16                   * r12 0x10               16                     es     0x0                0
  rsi 0x55555555801b     93824992247835         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517a     <main.main_Close>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r12d`. The number is 16 (in hex `0x10`). Before, `r12d` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeae8` and is now `0x10`. `rip` was `0x555555555177` and is now `0x55555555517a`. The instruction is 3 bytes long (`41 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 27, line 71: `mov eax, CLOSE`

*number of the system call*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Close>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555555177     93824992235895         r11 0x306              774                    ds     0x0                0
  rdx 0x10               16                     r12 0x10               16                     es     0x0                0
  rsi 0x55555555801b     93824992247835         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517f     <main.main_Close+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held 16 (in hex `0x10`). That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x10` and is now `0x3`. `rip` was `0x55555555517a` and is now `0x55555555517f`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 27, line 72: `mov edi, ebx`

*load the file*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Close+5>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555555177     93824992235895         r11 0x306              774                    ds     0x0                0
  rdx 0x10               16                     r12 0x10               16                     es     0x0                0
  rsi 0x55555555801b     93824992247835         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555181     <main.main_Close+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `3`. The same number was already there, so nothing looks different, but the copy did happen. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555517f` and is now `0x555555555181`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 27, line 73: `syscall`

*close it*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Close+7>:    syscall
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555555555183     93824992235907         r11 0x306              774                    ds     0x0                0
  rdx 0x10               16                     r12 0x10               16                     es     0x0                0
  rsi 0x55555555801b     93824992247835         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555183     <main.main_Close+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It calls Linux itself, without any library. `rax` says which service we want: 3 is `close`, and it closes a file. The values stand in `rdi`, `rsi`, `rdx`, `r10`, `r8` and `r9`. When Linux comes back, `rax` holds the answer: `0`. `rcx` and `r11` were used by the processor itself: they hold the way back and the flags.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x555555555177` and is now `0x555555555183`. `rip` was `0x555555555181` and is now `0x555555555183`. The instruction is 2 bytes long (`0f 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 27, line 74: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555183 <main.main_Close+9>:    lea    rdi,[rip+0x2ea1]        # 0x55555555802b
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555555183     93824992235907         r11 0x306              774                    ds     0x0                0
  rdx 0x10               16                     r12 0x10               16                     es     0x0                0
  rsi 0x55555555801b     93824992247835         r13 0x1                1                      fs     0x0                0
* rdi 0x55555555802b     93824992247851         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518a     <main.main_Close+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555802b` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x3` and is now `0x55555555802b`. `rip` was `0x555555555183` and is now `0x55555555518a`. The instruction is 7 bytes long (`48 8d 3d a1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 27, line 75: `mov esi, r12d`

*load the count*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Close+16>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555555183     93824992235907         r11 0x306              774                    ds     0x0                0
  rdx 0x10               16                     r12 0x10               16                     es     0x0                0
* rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802b     93824992247851         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518d     <main.main_Close+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is 16 (in hex `0x10`). Before, `esi` held `0x5555801b`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x55555555801b` and is now `0x10`. `rip` was `0x55555555518a` and is now `0x55555555518d`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 27, line 76: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555518d <main.main_Close+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555555183     93824992235907         r11 0x306              774                    ds     0x0                0
  rdx 0x10               16                     r12 0x10               16                     es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802b     93824992247851         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518f     <main.main_Close+21>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555518d` and is now `0x55555555518f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 27, line 77: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Close+21>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555194
(gdb) continue
(gdb) info registers
* rax 0x11               17                   * r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x10               16                     es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555194     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 17 (in hex `0x11`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x11`. `rcx` was `0x555555555183` and is now `0x0`. `rdx` was `0x10` and is now `0x0`. `rsi` was `0x10` and is now `0x0`. `rdi` was `0x55555555802b` and is now `0x7fffffffe7c0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x306` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555518f` and is now `0x555555555194`. The instruction is 5 bytes long (`e8 9c fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 27, line 79: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555194 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x10               16                     es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555196     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 17 (in hex `0x11`).
- **Registers:**  `rax` was `0x11` and is now `0x0`. `rip` was `0x555555555194` and is now `0x555555555196`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 27, line 80: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x10               16                     es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555519a     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555140    0x00007fffffffea20
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555196` and is now `0x55555555519a`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 25 of 27, line 81: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555519a <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519c     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeae8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x10` and is now `0x7fffffffeae8`. `rip` was `0x55555555519a` and is now `0x55555555519c`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `e8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 26 of 27, line 82: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x55555555519c <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555519d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555140    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x3` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555519c` and is now `0x55555555519d`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 27 of 27, line 83: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555519d <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0xe79e7c9829042826
(gdb) x/45xb 0x555555558010
0x555555558010:    0x64    0x69    0x72    0x65    0x63    0x74    0x2e    0x74
0x555555558018:    0x78    0x74    0x00    0x77    0x72    0x69    0x74    0x74
0x555555558020:    0x65    0x6e    0x20    0x62    0x79    0x20    0x68    0x61
0x555555558028:    0x6e    0x64    0x0a    0x25    0x64    0x20    0x62    0x79
0x555555558030:    0x74    0x65    0x73    0x20    0x77    0x72    0x69    0x74
0x555555558038:    0x74    0x65    0x6e    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x55555555519d` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `hexdump.asm`: the source code

```nasm
;
; FILE: hexdump.asm
;
; DESCRIPTION:
; Looks into a file byte by byte.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern fwrite                                                   ; writes bytes into a file
extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

ROW                           equ 8                             ; bytes in one row

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "tiny.wad", 0                                       ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Tiny:
  db        "PWAD"                                              ; kind of file
  dd        1                                                   ; how many parts it has
  dd        16                                                  ; where the list of parts begins
  dd        42                                                  ; the only part: one number
  dd        12, 4                                               ; part 0: its place and its size
  db        "HELLO", 0, 0, 0                                    ; part 0: its name, 8 bytes
Form_Place:
  db        "%04X  ", 0                                         ; place in the file
Form_Byte:
  db        "%02X ", 0                                          ; one byte
Text_No:
  db        "There is no such file.", 10, 0                     ; line for a mistake

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Row:
  resb      ROW                                                 ; one row of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows eight bytes as hex and as letters.
;
; @details A byte that is no letter becomes a point.
;
; @param   rdi  address of the bytes
; @param   esi  place in the file
; @retval  None
;
Show_Row:
.Show_Row_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       rbx, rdi                                            ; keep the address
  lea       rdi, [Form_Place]                                   ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the place
  xor       r12d, r12d                                          ; begin with byte 0
.Show_Row_Hex:
  lea       rdi, [Form_Byte]                                    ; load address of the line
  movzx     esi, byte [rbx+r12]                                 ; load one byte
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       r12d                                                ; go to the next one
  cmp       r12d, ROW                                           ; compare with the count
  jl        .Show_Row_Hex                                       ; repeat for all
  mov       edi, ' '                                            ; load the letter
  call      putchar wrt ..plt                                   ; leave a place free
  xor       r12d, r12d                                          ; begin with byte 0 again
.Show_Row_Letter:
  movzx     eax, byte [rbx+r12]                                 ; load one byte
  mov       edi, '.'                                            ; expect that it is no letter
  lea       r10d, [rax-32]                                      ; the letters begin with 32
  cmp       r10d, 95                                            ; and end before 127
  cmovb     edi, eax                                            ; take it if it is one
  call      putchar wrt ..plt                                   ; show it
  inc       r12d                                                ; go to the next one
  cmp       r12d, ROW                                           ; compare with the count
  jl        .Show_Row_Letter                                    ; repeat for all
  mov       edi, 10                                             ; load the letter
  call      putchar wrt ..plt                                   ; end the line
.Show_Row_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Writes a tiny file and shows all its bytes.
;
; @details It reads eight bytes at a time until nothing is left.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Name_File]                                    ; load address of the name
  lea       rsi, [Mode_Write]                                   ; load address of the way
  call      fopen wrt ..plt                                     ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Tiny]                                         ; place 1: address in memory
  mov       esi, 1                                              ; place 2: bytes of one thing
  mov       edx, 32                                             ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fwrite wrt ..plt                                    ; write 32 bytes
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
  lea       rdi, [Name_File]                                    ; load address of the name
  lea       rsi, [Mode_Read]                                    ; load address of the way
  call      fopen wrt ..plt                                     ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  xor       r12d, r12d                                          ; begin at place 0
.main_Next:
  lea       rdi, [Row]                                          ; place 1: address in memory
  mov       esi, 1                                              ; place 2: bytes of one thing
  mov       edx, ROW                                            ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fread wrt ..plt                                     ; read one row
  cmp       eax, ROW                                            ; was it a whole row?
  jne       .main_Close                                         ; no, that is the end
  lea       rdi, [Row]                                          ; load address of the row
  mov       esi, r12d                                           ; load the place
  call      Show_Row                                            ; show it
  add       r12d, ROW                                           ; go to the next row
  jmp       .main_Next                                          ; repeat
.main_Close:
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
  jmp       .main_Pop_Registers                                 ; done
.main_No_File:
  lea       rdi, [Text_No]                                      ; load address of the line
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
| 14       | `extern fclose`                                           | `fclose` is not in this file. The linker finds it in a library. |
| 15       | `extern fopen`                                            | `fopen` is not in this file. The linker finds it in a library. |
| 16       | `extern fread`                                            | `fread` is not in this file. The linker finds it in a library. |
| 17       | `extern fwrite`                                           | `fwrite` is not in this file. The linker finds it in a library. |
| 18       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 19       | `extern putchar`                                          | `putchar` is not in this file. The linker finds it in a library. |
| 21       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 23       | `ROW equ 8`                                               | It gives a number a name: `ROW` means `8` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 30       | `Name_File:`                                              | A name for the memory that follows. In the code, `Name_File` is the address of its first byte, and `[Name_File]` is what lies there. |
| 31       | `db "tiny.wad", 0`                                        | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 32       | `Mode_Write:`                                             | A name for the memory that follows. In the code, `Mode_Write` is the address of its first byte, and `[Mode_Write]` is what lies there. |
| 33       | `db "wb", 0`                                              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 34       | `Mode_Read:`                                              | A name for the memory that follows. In the code, `Mode_Read` is the address of its first byte, and `[Mode_Read]` is what lies there. |
| 35       | `db "rb", 0`                                              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 36       | `Tiny:`                                                   | A name for the memory that follows. In the code, `Tiny` is the address of its first byte, and `[Tiny]` is what lies there. |
| 37       | `db "PWAD"`                                               | It writes text into memory. `db` means 1 byte for each letter. |
| 38       | `dd 1`                                                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `dd 16`                                                   | It writes a number into memory. `dd` means 4 bytes for each number. |
| 40       | `dd 42`                                                   | It writes a number into memory. `dd` means 4 bytes for each number. |
| 41       | `dd 12, 4`                                                | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `db "HELLO", 0, 0, 0`                                     | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 43       | `Form_Place:`                                             | A name for the memory that follows. In the code, `Form_Place` is the address of its first byte, and `[Form_Place]` is what lies there. |
| 44       | `db "%04X ", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 45       | `Form_Byte:`                                              | A name for the memory that follows. In the code, `Form_Byte` is the address of its first byte, and `[Form_Byte]` is what lies there. |
| 46       | `db "%02X ", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 47       | `Text_No:`                                                | A name for the memory that follows. In the code, `Text_No` is the address of its first byte, and `[Text_No]` is what lies there. |
| 48       | `db "There is no such file.", 10, 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 54       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 55       | `Row:`                                                    | A name for the memory that follows. In the code, `Row` is the address of its first byte, and `[Row]` is what lies there. |
| 56       | `resb ROW`                                                | It reserves room in memory: `ROW` times 1 byte. It is 0 when the program starts. |
| 62       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 73       | `Show_Row:`                                               | The function `Show_Row` begins here. What it does: Shows eight bytes as hex and as letters. |
| 74       | `.Show_Row_Push_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Row_Push_Registers`. |
| 75       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 76       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 77       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 78       | `mov rbx, rdi`                                            | It copies the number in `rdi` into `rbx`. `rdi` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 79       | `lea rdi, [Form_Place]`                                   | It works out the address of `Form_Place` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 81       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 82       | `xor r12d, r12d`                                          | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 83       | `.Show_Row_Hex:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Row_Hex`. |
| 84       | `lea rdi, [Form_Byte]`                                    | It works out the address of `Form_Byte` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 85       | `movzx esi, byte [rbx+r12]`                               | It copies the number in memory at the address in `rbx` plus `r12` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 86       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 87       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 88       | `inc r12d`                                                | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 89       | `cmp r12d, ROW`                                           | It compares the number in `r12d` (4 bytes) with the number `ROW` (that is 8). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 90       | `jl .Show_Row_Hex`                                        | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Show_Row_Hex`. If no, it simply goes on with the next line. |
| 91       | `mov edi, ' '`                                            | It puts the letter (code 32) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 92       | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 93       | `xor r12d, r12d`                                          | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 94       | `.Show_Row_Letter:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Row_Letter`. |
| 95       | `movzx eax, byte [rbx+r12]`                               | It copies the number in memory at the address in `rbx` plus `r12` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 96       | `mov edi, '.'`                                            | It puts the letter . (code 46) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 97       | `lea r10d, [rax-32]`                                      | It works out the address in `rax` minus 32 and puts this address into `r10d`. It only calculates: it does not read the memory. No flag changes. |
| 98       | `cmp r10d, 95`                                            | It compares the number in `r10d` (4 bytes) with the number 95. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 99       | `cmovb edi, eax`                                          | It copies the number in `eax` into `edi`, but only if the first number was below the second, without a sign (CF is 1). If not, `edi` keeps its number. There is no jump. No flag changes. |
| 100      | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 101      | `inc r12d`                                                | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 102      | `cmp r12d, ROW`                                           | It compares the number in `r12d` (4 bytes) with the number `ROW` (that is 8). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 103      | `jl .Show_Row_Letter`                                     | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Show_Row_Letter`. If no, it simply goes on with the next line. |
| 104      | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 105      | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 106      | `.Show_Row_Pop_Registers:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Row_Pop_Registers`. |
| 107      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 108      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 109      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 110      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 120      | `main:`                                                   | The function `main` begins here. What it does: Writes a tiny file and shows all its bytes. |
| 121      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 122      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 123      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 124      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 125      | `lea rdi, [Name_File]`                                    | It works out the address of `Name_File` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 126      | `lea rsi, [Mode_Write]`                                   | It works out the address of `Mode_Write` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 127      | `call fopen wrt ..plt`                                    | It calls the function `fopen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fopen`. When `fopen` is done, its `ret` comes back to the next line. What `fopen` does: opens a file. The words `wrt ..plt` let the linker find it in a library. |
| 128      | `cmp rax, 0`                                              | It compares the number in `rax` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 129      | `je .main_No_File`                                        | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_No_File`. If no, it simply goes on with the next line. |
| 130      | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 131      | `lea rdi, [Tiny]`                                         | It works out the address of `Tiny` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 132      | `mov esi, 1`                                              | It puts the number 1 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 133      | `mov edx, 32`                                             | It puts the number 32 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 134      | `mov rcx, rbx`                                            | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 135      | `call fwrite wrt ..plt`                                   | It calls the function `fwrite`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fwrite`. When `fwrite` is done, its `ret` comes back to the next line. What `fwrite` does: writes bytes into a file. The words `wrt ..plt` let the linker find it in a library. |
| 136      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 137      | `call fclose wrt ..plt`                                   | It calls the function `fclose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fclose`. When `fclose` is done, its `ret` comes back to the next line. What `fclose` does: closes a file. The words `wrt ..plt` let the linker find it in a library. |
| 138      | `lea rdi, [Name_File]`                                    | It works out the address of `Name_File` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 139      | `lea rsi, [Mode_Read]`                                    | It works out the address of `Mode_Read` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 140      | `call fopen wrt ..plt`                                    | It calls the function `fopen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fopen`. When `fopen` is done, its `ret` comes back to the next line. What `fopen` does: opens a file. The words `wrt ..plt` let the linker find it in a library. |
| 141      | `cmp rax, 0`                                              | It compares the number in `rax` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 142      | `je .main_No_File`                                        | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_No_File`. If no, it simply goes on with the next line. |
| 143      | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 144      | `xor r12d, r12d`                                          | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 145      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 146      | `lea rdi, [Row]`                                          | It works out the address of `Row` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 147      | `mov esi, 1`                                              | It puts the number 1 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 148      | `mov edx, ROW`                                            | It puts the number `ROW` (that is 8) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 149      | `mov rcx, rbx`                                            | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 150      | `call fread wrt ..plt`                                    | It calls the function `fread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fread`. When `fread` is done, its `ret` comes back to the next line. What `fread` does: reads bytes from a file. The words `wrt ..plt` let the linker find it in a library. |
| 151      | `cmp eax, ROW`                                            | It compares the number in `eax` (4 bytes) with the number `ROW` (that is 8). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 152      | `jne .main_Close`                                         | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 153      | `lea rdi, [Row]`                                          | It works out the address of `Row` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 154      | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 155      | `call Show_Row`                                           | It calls the function `Show_Row`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Row`. When `Show_Row` is done, its `ret` comes back to the next line. What `Show_Row` does: Shows eight bytes as hex and as letters. |
| 156      | `add r12d, ROW`                                           | It adds the number `ROW` (that is 8) to `r12d` (4 bytes). The sum stays in `r12d`. Writing to `r12d` sets the upper half of `r12` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 157      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 158      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 159      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 160      | `call fclose wrt ..plt`                                   | It calls the function `fclose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fclose`. When `fclose` is done, its `ret` comes back to the next line. What `fclose` does: closes a file. The words `wrt ..plt` let the linker find it in a library. |
| 161      | `jmp .main_Pop_Registers`                                 | It jumps to `.main_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 162      | `.main_No_File:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_No_File`. |
| 163      | `lea rdi, [Text_No]`                                      | It works out the address of `Text_No` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 164      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 165      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 166      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 167      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 168      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 169      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 170      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 171      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 177      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `hexdump` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK054
$ nasm -f elf64 hexdump.asm
$ gcc hexdump.o -o hexdump
$ gdb -q ./hexdump
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555209 in main ()
(gdb) x/i $rip
=> 0x555555555209 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 54 hexdump
```

#### Step 1 of 670, line 122: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555209 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557d98     93824992247192         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x55555555520a     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
0x7fffffffe810:    0x00007fffffffe850    0x00007ffff7fe2d46
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7e8` becomes `0x7fffffffe7e0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7e8` and is now `0x7fffffffe7e0`. `rip` was `0x555555555209` and is now `0x55555555520a`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7e0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 670, line 123: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555520a <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557d98     93824992247192         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7d8     0x7fffffffe7d8       * rip    0x55555555520c     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
0x7fffffffe808:    0x0000555555555209    0x00007fffffffe850
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7e0` becomes `0x7fffffffe7d8`. Then the number `0x7fffffffe918` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7e0` and is now `0x7fffffffe7d8`. `rip` was `0x55555555520a` and is now `0x55555555520c`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7d8`, holds `18 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe918`.

#### Step 3 of 670, line 124: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555520c <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557d98     93824992247192         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555210     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** `rsp` held `0x7fffffffe7d8`. The processor calculates 0x7fffffffe7d8 − 8 = 0x7fffffffe7d0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7d8` and is now `0x7fffffffe7d0`. `rip` was `0x55555555520c` and is now `0x555555555210`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 670, line 125: `lea rdi, [Name_File]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555555210 <main+7>:    lea    rdi,[rip+0x2df9]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557d98     93824992247192         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555217     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Name_File`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555210` and is now `0x555555555217`. The instruction is 7 bytes long (`48 8d 3d f9 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 670, line 126: `lea rsi, [Mode_Write]`

*load address of the way*

```text
(gdb) x/i $rip
=> 0x555555555217 <main+14>:    lea    rsi,[rip+0x2dfb]        # 0x555555558019
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557d98     93824992247192         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
* rsi 0x555555558019     93824992247833         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555521e     <main+21>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558019` goes into `rsi`. This is the address of `Mode_Write`.
- **Registers:**  `rsi` was `0x7fffffffe918` and is now `0x555555558019`. `rip` was `0x555555555217` and is now `0x55555555521e`. The instruction is 7 bytes long (`48 8d 35 fb 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 670, line 127: `call fopen wrt ..plt`

*open the file*

```text
(gdb) x/i $rip
=> 0x55555555521e <main+21>:    call   0x555555555070 <fopen@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559010     93824992251920       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1b6              438                    ss     0x2b               43
* rcx 0x3                3                    * r11 0x202              514                    ds     0x0                0
* rdx 0x4                4                      r12 0x7fffffffe918     140737488349464        es     0x0                0
* rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801b     93824992247835         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555223     <main+26>           gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It calls a function that we did not write: `fopen wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559010`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555559010`. `rcx` was `0x555555557d98` and is now `0x3`. `rdx` was `0x7fffffffe928` and is now `0x4`. `rsi` was `0x555555558019` and is now `0x2c`. `rdi` was `0x555555558010` and is now `0x55555555801b`. `r8` was `0x7ffff7e12680` and is now `0x0`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1b6`. `r11` was `0x203` and is now `0x202`. `rip` was `0x55555555521e` and is now `0x555555555223`. The instruction is 5 bytes long (`e8 4d fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 670, line 128: `cmp rax, 0`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555555223 <main+26>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801b     93824992247835         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555227     <main+30>           gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** `cmp` compares `rax`, which holds `0x555555559010`, with the number `0`. Secretly it subtracts: 0x555555559010 − 0 = 0x555555559010. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555223` and is now `0x555555555227`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 670, line 129: `je .main_No_File`

*no, say it*

```text
(gdb) x/i $rip
=> 0x555555555227 <main+30>:    je     0x5555555552ad <main.main_No_File>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801b     93824992247835         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555522d     <main+36>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555227` and is now `0x55555555522d`. The instruction is 6 bytes long (`0f 84 80 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 670, line 130: `mov rbx, rax`

*keep the file*

```text
(gdb) x/i $rip
=> 0x55555555522d <main+36>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
* rbx 0x555555559010     93824992251920         r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801b     93824992247835         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555230     <main+39>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x555555559010`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x555555559010`. `rip` was `0x55555555522d` and is now `0x555555555230`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 670, line 131: `lea rdi, [Tiny]`

*place 1: address in memory*

```text
(gdb) x/i $rip
=> 0x555555555230 <main+39>:    lea    rdi,[rip+0x2de8]        # 0x55555555801f
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801f     93824992247839         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555237     <main+46>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801f` goes into `rdi`. This is the address of `Tiny`.
- **Registers:**  `rdi` was `0x55555555801b` and is now `0x55555555801f`. `rip` was `0x555555555230` and is now `0x555555555237`. The instruction is 7 bytes long (`48 8d 3d e8 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 670, line 132: `mov esi, 1`

*place 2: bytes of one thing*

```text
(gdb) x/i $rip
=> 0x555555555237 <main+46>:    mov    esi,0x1
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffe918     140737488349464        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801f     93824992247839         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555523c     <main+51>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It puts the number `1` into `esi`. That fills 4 bytes. Before, `esi` held 44 (in hex `0x2c`). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2c` and is now `0x1`. `rip` was `0x555555555237` and is now `0x55555555523c`. The instruction is 5 bytes long (`be 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 670, line 133: `mov edx, 32`

*place 3: how many things*

```text
(gdb) x/i $rip
=> 0x55555555523c <main+51>:    mov    edx,0x20
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1b6              438                    ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
* rdx 0x20               32                     r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801f     93824992247839         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555241     <main+56>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It puts the number 32 (in hex `0x20`) into `edx`. That fills 4 bytes. Before, `edx` held `4`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x4` and is now `0x20`. `rip` was `0x55555555523c` and is now `0x555555555241`. The instruction is 5 bytes long (`ba 20 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 670, line 134: `mov rcx, rbx`

*place 4: the file*

```text
(gdb) x/i $rip
=> 0x555555555241 <main+56>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1b6              438                    ss     0x2b               43
* rcx 0x555555559010     93824992251920         r11 0x202              514                    ds     0x0                0
  rdx 0x20               32                     r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801f     93824992247839         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555244     <main+59>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is `0x555555559010`. Before, `rcx` held `3`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x3` and is now `0x555555559010`. `rip` was `0x555555555241` and is now `0x555555555244`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 670, line 135: `call fwrite wrt ..plt`

*write 32 bytes*

```text
(gdb) x/i $rip
=> 0x555555555244 <main+59>:    call   0x555555555080 <fwrite@plt>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r9  0x20               32                     cs     0x33               51
  rbx 0x555555559010     93824992251920       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x20               32                   * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x5555555590f0     93824992252144         r12 0x7fffffffe918     140737488349464        es     0x0                0
* rsi 0x5555555590f0     93824992252144         r13 0x1                1                      fs     0x0                0
* rdi 0x5555555591f0     93824992252400         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555249     <main+64>           gs_base 0x0                0
* r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It calls a function that we did not write: `fwrite wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555559010` and is now `0x20`. `rcx` was `0x555555559010` and is now `0x20`. `rdx` was `0x20` and is now `0x5555555590f0`. `rsi` was `0x1` and is now `0x5555555590f0`. `rdi` was `0x55555555801f` and is now `0x5555555591f0`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x20`. `r10` was `0x1b6` and is now `0x1010`. `r11` was `0x202` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555244` and is now `0x555555555249`. The instruction is 5 bytes long (`e8 37 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 670, line 136: `mov rdi, rbx`

*load the file*

```text
(gdb) x/i $rip
=> 0x555555555249 <main+64>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x20               32                     cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x20               32                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x5555555590f0     93824992252144         r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x5555555590f0     93824992252144         r13 0x1                1                      fs     0x0                0
* rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555524c     <main+67>           gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x555555559010`. Before, `rdi` held `0x5555555591f0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x5555555591f0` and is now `0x555555559010`. `rip` was `0x555555555249` and is now `0x55555555524c`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 670, line 137: `call fclose wrt ..plt`

*close it*

```text
(gdb) x/i $rip
=> 0x55555555524c <main+67>:    call   0x555555555050 <fclose@plt>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0xb5bbe491091d97df -5351432420625377313   cs     0x33               51
  rbx 0x555555559010     93824992251920       * r10 0x1e1              481                    ss     0x2b               43
* rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe918     140737488349464        es     0x0                0
* rsi 0x5555555591f0     93824992252400         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555251     <main+72>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It calls a function that we did not write: `fclose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x20` and is now `0x0`. `rcx` was `0x20` and is now `0x555555559`. `rdx` was `0x5555555590f0` and is now `0xf`. `rsi` was `0x5555555590f0` and is now `0x5555555591f0`. `r8` was `0x1` and is now `0x1e0`. `r9` was `0x20` and is now `0xb5bbe491091d97df`. `r10` was `0x1010` and is now `0x1e1`. `rip` was `0x55555555524c` and is now `0x555555555251`. The instruction is 5 bytes long (`e8 ff fd ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 670, line 138: `lea rdi, [Name_File]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555555251 <main+72>:    lea    rdi,[rip+0x2db8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xb5bbe491091d97df -5351432420625377313   cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x5555555591f0     93824992252400         r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555258     <main+79>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Name_File`.
- **Registers:**  `rdi` was `0x555555559010` and is now `0x555555558010`. `rip` was `0x555555555251` and is now `0x555555555258`. The instruction is 7 bytes long (`48 8d 3d b8 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 670, line 139: `lea rsi, [Mode_Read]`

*load address of the way*

```text
(gdb) x/i $rip
=> 0x555555555258 <main+79>:    lea    rsi,[rip+0x2dbd]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xb5bbe491091d97df -5351432420625377313   cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe918     140737488349464        es     0x0                0
* rsi 0x55555555801c     93824992247836         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555525f     <main+86>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `rsi`. This is the address of `Mode_Read`.
- **Registers:**  `rsi` was `0x5555555591f0` and is now `0x55555555801c`. `rip` was `0x555555555258` and is now `0x55555555525f`. The instruction is 7 bytes long (`48 8d 35 bd 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 670, line 140: `call fopen wrt ..plt`

*open the file*

```text
(gdb) x/i $rip
=> 0x55555555525f <main+86>:    call   0x555555555070 <fopen@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559010     93824992251920       * r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920       * r10 0x0                0                      ss     0x2b               43
* rcx 0x3                3                    * r11 0x202              514                    ds     0x0                0
* rdx 0x8                8                      r12 0x7fffffffe918     140737488349464        es     0x0                0
* rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801e     93824992247838         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555264     <main+91>           gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It calls a function that we did not write: `fopen wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559010`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555559010`. `rcx` was `0x555555559` and is now `0x3`. `rdx` was `0xf` and is now `0x8`. `rsi` was `0x55555555801c` and is now `0x2c`. `rdi` was `0x555555558010` and is now `0x55555555801e`. `r8` was `0x1e0` and is now `0x0`. `r9` was `0xb5bbe491091d97df` and is now `0x0`. `r10` was `0x1e1` and is now `0x0`. `r11` was `0x7ffff7e12ac0` and is now `0x202`. `rip` was `0x55555555525f` and is now `0x555555555264`. The instruction is 5 bytes long (`e8 0c fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 670, line 141: `cmp rax, 0`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555555264 <main+91>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801e     93824992247838         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555268     <main+95>           gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** `cmp` compares `rax`, which holds `0x555555559010`, with the number `0`. Secretly it subtracts: 0x555555559010 − 0 = 0x555555559010. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555264` and is now `0x555555555268`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 670, line 142: `je .main_No_File`

*no, say it*

```text
(gdb) x/i $rip
=> 0x555555555268 <main+95>:    je     0x5555555552ad <main.main_No_File>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801e     93824992247838         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555526a     <main+97>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555268` and is now `0x55555555526a`. The instruction is 2 bytes long (`74 43`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 670, line 143: `mov rbx, rax`

*keep the file*

```text
(gdb) x/i $rip
=> 0x55555555526a <main+97>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801e     93824992247838         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555526d     <main+100>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x555555559010`. The same number was already there, so nothing looks different, but the copy did happen. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555526a` and is now `0x55555555526d`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 670, line 144: `xor r12d, r12d`

*begin at place 0*

```text
(gdb) x/i $rip
=> 0x55555555526d <main+100>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                    * r12 0x0                0                      es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801e     93824992247838         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555270     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `0xffffe918` (with a sign that is -5864).
- **Registers:**  `r12` was `0x7fffffffe918` and is now `0x0`. `rip` was `0x55555555526d` and is now `0x555555555270`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 670, line 146: `lea rdi, [Row]`

*place 1: address in memory*

```text
(gdb) x/i $rip
=> 0x555555555270 <main.main_Next>:    lea    rdi,[rip+0x2df1]        # 0x555555558068
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x0                0                      es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558068     93824992247912         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555277     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558068` goes into `rdi`. This is the address of `Text_No+28`.
- **Registers:**  `rdi` was `0x55555555801e` and is now `0x555555558068`. `rip` was `0x555555555270` and is now `0x555555555277`. The instruction is 7 bytes long (`48 8d 3d f1 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 670, line 147: `mov esi, 1`

*place 2: bytes of one thing*

```text
(gdb) x/i $rip
=> 0x555555555277 <main.main_Next+7>:    mov    esi,0x1
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x0                0                      es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558068     93824992247912         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555527c     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It puts the number `1` into `esi`. That fills 4 bytes. Before, `esi` held 44 (in hex `0x2c`). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2c` and is now `0x1`. `rip` was `0x555555555277` and is now `0x55555555527c`. The instruction is 5 bytes long (`be 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 670, line 148: `mov edx, ROW`

*place 3: how many things*

```text
(gdb) x/i $rip
=> 0x55555555527c <main.main_Next+12>:    mov    edx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558068     93824992247912         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555281     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It puts the number `8` into `edx`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555527c` and is now `0x555555555281`. The instruction is 5 bytes long (`ba 08 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 670, line 149: `mov rcx, rbx`

*place 4: the file*

```text
(gdb) x/i $rip
=> 0x555555555281 <main.main_Next+17>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
* rcx 0x555555559010     93824992251920         r11 0x202              514                    ds     0x0                0
  rdx 0x8                8                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558068     93824992247912         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555284     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is `0x555555559010`. Before, `rcx` held `3`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x3` and is now `0x555555559010`. `rip` was `0x555555555281` and is now `0x555555555284`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 670, line 150: `call fread wrt ..plt`

*read one row*

```text
(gdb) x/i $rip
=> 0x555555555284 <main.main_Next+20>:    call   0x555555555040 <fread@plt>
(gdb) nexti
(gdb) info registers
* rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
* rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
* rdx 0x5555555590f0     93824992252144         r12 0x0                0                      es     0x0                0
* rsi 0x144415750        5440100176             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558068     93824992247912         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555289     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It calls a function that we did not write: `fread wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555559010` and is now `0x8`. `rcx` was `0x555555559010` and is now `0x5555555590f0`. `rdx` was `0x8` and is now `0x5555555590f0`. `rsi` was `0x1` and is now `0x144415750`. `rip` was `0x555555555284` and is now `0x555555555289`. The instruction is 5 bytes long (`e8 b7 fd ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 670, line 151: `cmp eax, ROW`

*was it a whole row?*

```text
(gdb) x/i $rip
=> 0x555555555289 <main.main_Next+25>:    cmp    eax,0x8
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
  rdx 0x5555555590f0     93824992252144         r12 0x0                0                      es     0x0                0
  rsi 0x144415750        5440100176             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558068     93824992247912         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555528c     <main.main_Next+28>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** `cmp` compares `eax`, which holds `8`, with the number `8`. Secretly it subtracts: 8 − 8 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555289` and is now `0x55555555528c`. The instruction is 3 bytes long (`83 f8 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 670, line 152: `jne .main_Close`

*no, that is the end*

```text
(gdb) x/i $rip
=> 0x55555555528c <main.main_Next+28>:    jne    0x5555555552a3 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
  rdx 0x5555555590f0     93824992252144         r12 0x0                0                      es     0x0                0
  rsi 0x144415750        5440100176             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558068     93824992247912         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555528e     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555528c` and is now `0x55555555528e`. The instruction is 2 bytes long (`75 15`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 670, line 153: `lea rdi, [Row]`

*load address of the row*

```text
(gdb) x/i $rip
=> 0x55555555528e <main.main_Next+30>:    lea    rdi,[rip+0x2dd3]        # 0x555555558068
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
  rdx 0x5555555590f0     93824992252144         r12 0x0                0                      es     0x0                0
  rsi 0x144415750        5440100176             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558068     93824992247912         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555295     <main.main_Next+37>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558068` goes into `rdi`. This is the address of `Text_No+28`.
- **Registers:**  `rip` was `0x55555555528e` and is now `0x555555555295`. The instruction is 7 bytes long (`48 8d 3d d3 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 670, line 154: `mov esi, r12d`

*load the place*

```text
(gdb) x/i $rip
=> 0x555555555295 <main.main_Next+37>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
  rdx 0x5555555590f0     93824992252144         r12 0x0                0                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558068     93824992247912         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555298     <main.main_Next+40>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x0000555555555209
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `0`. Before, `esi` held `0x44415750`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x144415750` and is now `0x0`. `rip` was `0x555555555295` and is now `0x555555555298`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 670, line 155: `call Show_Row`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555298 <main.main_Next+40>:    call   0x555555555190 <Show_Row.Show_Row_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
  rdx 0x5555555590f0     93824992252144         r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558068     93824992247912         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7c8     0x7fffffffe7c8       * rip    0x555555555190     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c8:    0x000055555555529d    0x0000000000000000
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555529d`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Row`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe7d0` and is now `0x7fffffffe7c8`. `rip` was `0x555555555298` and is now `0x555555555190`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7c8`, holds `9d 52 55 55 55 55 00 00`. As a number that is `0x55555555529d`.

#### Step 34 of 670, line 75: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555190 <Show_Row.Show_Row_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
  rdx 0x5555555590f0     93824992252144         r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558068     93824992247912         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555555191     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7c8` becomes `0x7fffffffe7c0`. Then the number `0x555555559010` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7c8` and is now `0x7fffffffe7c0`. `rip` was `0x555555555190` and is now `0x555555555191`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7c0`, holds `10 90 55 55 55 55 00 00`. As a number that is `0x555555559010`.

#### Step 35 of 670, line 76: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555191 <Show_Row.Show_Row_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
  rdx 0x5555555590f0     93824992252144         r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558068     93824992247912         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7b8     0x7fffffffe7b8       * rip    0x555555555193     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b8:    0x0000000000000000    0x0000555555559010
0x7fffffffe7c8:    0x000055555555529d    0x0000000000000000
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7c0` becomes `0x7fffffffe7b8`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7c0` and is now `0x7fffffffe7b8`. `rip` was `0x555555555191` and is now `0x555555555193`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7b8`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 36 of 670, line 77: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555193 <Show_Row.Show_Row_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
  rdx 0x5555555590f0     93824992252144         r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558068     93824992247912         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555555197     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `rsp` held `0x7fffffffe7b8`. The processor calculates 0x7fffffffe7b8 − 8 = 0x7fffffffe7b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7b8` and is now `0x7fffffffe7b0`. `rip` was `0x555555555193` and is now `0x555555555197`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 37 of 670, line 78: `mov rbx, rdi`

*keep the address*

```text
(gdb) x/i $rip
=> 0x555555555197 <Show_Row.Show_Row_Push_Registers+7>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555558068     93824992247912         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
  rdx 0x5555555590f0     93824992252144         r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558068     93824992247912         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x55555555519a     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x555555558068`. Before, `rbx` held `0x555555559010`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x555555559010` and is now `0x555555558068`. `rip` was `0x555555555197` and is now `0x55555555519a`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 670, line 79: `lea rdi, [Form_Place]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555519a <Show_Row.Show_Row_Push_Registers+10>:    lea    rdi,[rip+0x2e9e]        # 0x55555555803f
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
  rdx 0x5555555590f0     93824992252144         r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555555803f     93824992247871         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551a1     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803f` goes into `rdi`. This is the address of `Form_Place`.
- **Registers:**  `rdi` was `0x555555558068` and is now `0x55555555803f`. `rip` was `0x55555555519a` and is now `0x5555555551a1`. The instruction is 7 bytes long (`48 8d 3d 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 670, line 80: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Show_Row.Show_Row_Push_Registers+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555555590f0     93824992252144         r11 0x202              514                    ds     0x0                0
  rdx 0x5555555590f0     93824992252144         r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803f     93824992247871         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551a3     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `8`.
- **Registers:**  `rax` was `0x8` and is now `0x0`. `rip` was `0x5555555551a1` and is now `0x5555555551a3`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 670, line 81: `call printf wrt ..plt`

*show the place*

```text
(gdb) x/i $rip
=> 0x5555555551a3 <Show_Row.Show_Row_Push_Registers+19>:    call   0x555555555060 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551a8     <Show_Row.Show_Row_…   gs_base 0x0                0
* r8  0x6                6                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x6`. `rcx` was `0x5555555590f0` and is now `0x0`. `rdx` was `0x5555555590f0` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe600`. `rdi` was `0x55555555803f` and is now `0x7fffffffe5d0`. `r8` was `0x0` and is now `0x6`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x202` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551a3` and is now `0x5555555551a8`. The instruction is 5 bytes long (`e8 b8 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 670, line 82: `xor r12d, r12d`

*begin with byte 0*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Show_Row.Show_Row_Push_Registers+24>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551ab     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x6                6                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `0`.
- **Registers:**  `rip` was `0x5555555551a8` and is now `0x5555555551ab`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 670, line 84: `lea rdi, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Row.Show_Row_Hex>:    lea    rdi,[rip+0x2e94]        # 0x555555558046
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b2     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x6                6                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558046` goes into `rdi`. This is the address of `Form_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe5d0` and is now `0x555555558046`. `rip` was `0x5555555551ab` and is now `0x5555555551b2`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 670, line 85: `movzx esi, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Row.Show_Row_Hex+7>:    movzx  esi,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x555555558068
0x555555558068:    0x50
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x50               80                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b7     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x6                6                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/1xb 0x555555558068
0x555555558068:    0x50
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558068` and `r12` holds `0`. It calculates `rbx+r12` and gets `0x555555558068`. That is the place that we call `Text_No+28`. It takes the small number 80 (in hex `0x50`) from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 80 (in hex `0x50`).
- **Registers:**  `rsi` was `0x7fffffffe600` and is now `0x50`. `rip` was `0x5555555551b2` and is now `0x5555555551b7`. The instruction is 5 bytes long (`42 0f b6 34 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558068` (`Text_No+28`): `50`. The lowest byte stands first. Reading does not change them.

#### Step 44 of 670, line 86: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <Show_Row.Show_Row_Hex+12>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x50               80                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b9     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x6                6                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `6`.
- **Registers:**  `rax` was `0x6` and is now `0x0`. `rip` was `0x5555555551b7` and is now `0x5555555551b9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 670, line 87: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <Show_Row.Show_Row_Hex+14>:    call   0x555555555060 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551be     <Show_Row.Show_Row_…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x50` and is now `0x7fffffffe601`. `rdi` was `0x555555558046` and is now `0x7fffffffe5d0`. `r8` was `0x6` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x5555555551b9` and is now `0x5555555551be`. The instruction is 5 bytes long (`e8 a2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 670, line 88: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x5555555551be <Show_Row.Show_Row_Hex+19>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551c1     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `r12d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r12` was `0x0` and is now `0x1`. `rip` was `0x5555555551be` and is now `0x5555555551c1`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 670, line 89: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x5555555551c1 <Show_Row.Show_Row_Hex+22>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551c5     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `cmp` compares `r12d`, which holds `1`, with the number `8`. Secretly it subtracts: 1 − 8 = -7. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551c1` and is now `0x5555555551c5`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 670, line 90: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <Show_Row.Show_Row_Hex+26>:    jl     0x5555555551ab <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551ab     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Hex`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551c5` and is now `0x5555555551ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 670, line 84: `lea rdi, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Row.Show_Row_Hex>:    lea    rdi,[rip+0x2e94]        # 0x555555558046
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b2     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558046` goes into `rdi`. This is the address of `Form_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe5d0` and is now `0x555555558046`. `rip` was `0x5555555551ab` and is now `0x5555555551b2`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 670, line 85: `movzx esi, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Row.Show_Row_Hex+7>:    movzx  esi,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x555555558069
0x555555558069:    0x57
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x57               87                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b7     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/1xb 0x555555558069
0x555555558069:    0x57
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558068` and `r12` holds `1`. It calculates `rbx+r12` and gets `0x555555558069`. That is the place that we call `Text_No+29`. It takes the small number 87 (in hex `0x57`) from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 87 (in hex `0x57`).
- **Registers:**  `rsi` was `0x7fffffffe601` and is now `0x57`. `rip` was `0x5555555551b2` and is now `0x5555555551b7`. The instruction is 5 bytes long (`42 0f b6 34 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558069` (`Text_No+29`): `57`. The lowest byte stands first. Reading does not change them.

#### Step 51 of 670, line 86: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <Show_Row.Show_Row_Hex+12>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x57               87                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b9     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x5555555551b7` and is now `0x5555555551b9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 670, line 87: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <Show_Row.Show_Row_Hex+14>:    call   0x555555555060 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551be     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x57` and is now `0x7fffffffe601`. `rdi` was `0x555555558046` and is now `0x7fffffffe5d0`. `rip` was `0x5555555551b9` and is now `0x5555555551be`. The instruction is 5 bytes long (`e8 a2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 670, line 88: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x5555555551be <Show_Row.Show_Row_Hex+19>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551c1     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `r12d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r12` was `0x1` and is now `0x2`. `rip` was `0x5555555551be` and is now `0x5555555551c1`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 670, line 89: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x5555555551c1 <Show_Row.Show_Row_Hex+22>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551c5     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `cmp` compares `r12d`, which holds `2`, with the number `8`. Secretly it subtracts: 2 − 8 = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551c1` and is now `0x5555555551c5`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 670, line 90: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <Show_Row.Show_Row_Hex+26>:    jl     0x5555555551ab <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551ab     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Hex`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551c5` and is now `0x5555555551ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 670, line 84: `lea rdi, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Row.Show_Row_Hex>:    lea    rdi,[rip+0x2e94]        # 0x555555558046
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b2     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558046` goes into `rdi`. This is the address of `Form_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe5d0` and is now `0x555555558046`. `rip` was `0x5555555551ab` and is now `0x5555555551b2`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 670, line 85: `movzx esi, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Row.Show_Row_Hex+7>:    movzx  esi,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x55555555806a
0x55555555806a:    0x41
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b7     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/1xb 0x55555555806a
0x55555555806a:    0x41
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558068` and `r12` holds `2`. It calculates `rbx+r12` and gets `0x55555555806a`. That is the place that we call `Text_No+30`. It takes the small number 65 (in hex `0x41`) from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 65 (in hex `0x41`).
- **Registers:**  `rsi` was `0x7fffffffe601` and is now `0x41`. `rip` was `0x5555555551b2` and is now `0x5555555551b7`. The instruction is 5 bytes long (`42 0f b6 34 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555806a` (`Text_No+30`): `41`. The lowest byte stands first. Reading does not change them.

#### Step 58 of 670, line 86: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <Show_Row.Show_Row_Hex+12>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b9     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x5555555551b7` and is now `0x5555555551b9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 670, line 87: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <Show_Row.Show_Row_Hex+14>:    call   0x555555555060 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551be     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x41` and is now `0x7fffffffe601`. `rdi` was `0x555555558046` and is now `0x7fffffffe5d0`. `rip` was `0x5555555551b9` and is now `0x5555555551be`. The instruction is 5 bytes long (`e8 a2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 670, line 88: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x5555555551be <Show_Row.Show_Row_Hex+19>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551c1     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `r12d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r12` was `0x2` and is now `0x3`. `rip` was `0x5555555551be` and is now `0x5555555551c1`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 670, line 89: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x5555555551c1 <Show_Row.Show_Row_Hex+22>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551c5     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `cmp` compares `r12d`, which holds `3`, with the number `8`. Secretly it subtracts: 3 − 8 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551c1` and is now `0x5555555551c5`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 670, line 90: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <Show_Row.Show_Row_Hex+26>:    jl     0x5555555551ab <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551ab     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Hex`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551c5` and is now `0x5555555551ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 670, line 84: `lea rdi, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Row.Show_Row_Hex>:    lea    rdi,[rip+0x2e94]        # 0x555555558046
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b2     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558046` goes into `rdi`. This is the address of `Form_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe5d0` and is now `0x555555558046`. `rip` was `0x5555555551ab` and is now `0x5555555551b2`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 670, line 85: `movzx esi, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Row.Show_Row_Hex+7>:    movzx  esi,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x55555555806b
0x55555555806b:    0x44
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b7     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/1xb 0x55555555806b
0x55555555806b:    0x44
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558068` and `r12` holds `3`. It calculates `rbx+r12` and gets `0x55555555806b`. That is the place that we call `Text_No+31`. It takes the small number 68 (in hex `0x44`) from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 68 (in hex `0x44`).
- **Registers:**  `rsi` was `0x7fffffffe601` and is now `0x44`. `rip` was `0x5555555551b2` and is now `0x5555555551b7`. The instruction is 5 bytes long (`42 0f b6 34 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555806b` (`Text_No+31`): `44`. The lowest byte stands first. Reading does not change them.

#### Step 65 of 670, line 86: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <Show_Row.Show_Row_Hex+12>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b9     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x5555555551b7` and is now `0x5555555551b9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 670, line 87: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <Show_Row.Show_Row_Hex+14>:    call   0x555555555060 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551be     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x44` and is now `0x7fffffffe601`. `rdi` was `0x555555558046` and is now `0x7fffffffe5d0`. `rip` was `0x5555555551b9` and is now `0x5555555551be`. The instruction is 5 bytes long (`e8 a2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 670, line 88: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x5555555551be <Show_Row.Show_Row_Hex+19>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551c1     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `r12d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r12` was `0x3` and is now `0x4`. `rip` was `0x5555555551be` and is now `0x5555555551c1`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 670, line 89: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x5555555551c1 <Show_Row.Show_Row_Hex+22>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551c5     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `cmp` compares `r12d`, which holds `4`, with the number `8`. Secretly it subtracts: 4 − 8 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551c1` and is now `0x5555555551c5`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 670, line 90: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <Show_Row.Show_Row_Hex+26>:    jl     0x5555555551ab <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551ab     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Hex`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551c5` and is now `0x5555555551ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 670, line 84: `lea rdi, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Row.Show_Row_Hex>:    lea    rdi,[rip+0x2e94]        # 0x555555558046
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b2     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558046` goes into `rdi`. This is the address of `Form_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe5d0` and is now `0x555555558046`. `rip` was `0x5555555551ab` and is now `0x5555555551b2`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 670, line 85: `movzx esi, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Row.Show_Row_Hex+7>:    movzx  esi,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x55555555806c
0x55555555806c:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b7     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/1xb 0x55555555806c
0x55555555806c:    0x01
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558068` and `r12` holds `4`. It calculates `rbx+r12` and gets `0x55555555806c`. That is the place that we call `Text_No+32`. It takes the small number `1` from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rsi` was `0x7fffffffe601` and is now `0x1`. `rip` was `0x5555555551b2` and is now `0x5555555551b7`. The instruction is 5 bytes long (`42 0f b6 34 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555806c` (`Text_No+32`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 72 of 670, line 86: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <Show_Row.Show_Row_Hex+12>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b9     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x5555555551b7` and is now `0x5555555551b9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 670, line 87: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <Show_Row.Show_Row_Hex+14>:    call   0x555555555060 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551be     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x1` and is now `0x7fffffffe601`. `rdi` was `0x555555558046` and is now `0x7fffffffe5d0`. `rip` was `0x5555555551b9` and is now `0x5555555551be`. The instruction is 5 bytes long (`e8 a2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 74 of 670, line 88: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x5555555551be <Show_Row.Show_Row_Hex+19>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551c1     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `r12d` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `r12` was `0x4` and is now `0x5`. `rip` was `0x5555555551be` and is now `0x5555555551c1`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 670, line 89: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x5555555551c1 <Show_Row.Show_Row_Hex+22>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551c5     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `cmp` compares `r12d`, which holds `5`, with the number `8`. Secretly it subtracts: 5 − 8 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551c1` and is now `0x5555555551c5`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 670, line 90: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <Show_Row.Show_Row_Hex+26>:    jl     0x5555555551ab <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551ab     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Hex`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551c5` and is now `0x5555555551ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 670, line 84: `lea rdi, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Row.Show_Row_Hex>:    lea    rdi,[rip+0x2e94]        # 0x555555558046
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b2     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558046` goes into `rdi`. This is the address of `Form_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe5d0` and is now `0x555555558046`. `rip` was `0x5555555551ab` and is now `0x5555555551b2`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 670, line 85: `movzx esi, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Row.Show_Row_Hex+7>:    movzx  esi,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x55555555806d
0x55555555806d:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b7     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/1xb 0x55555555806d
0x55555555806d:    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558068` and `r12` holds `5`. It calculates `rbx+r12` and gets `0x55555555806d`. That is the place that we call `Text_No+33`. It takes the small number `0` from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe601` and is now `0x0`. `rip` was `0x5555555551b2` and is now `0x5555555551b7`. The instruction is 5 bytes long (`42 0f b6 34 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555806d` (`Text_No+33`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 79 of 670, line 86: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <Show_Row.Show_Row_Hex+12>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b9     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x5555555551b7` and is now `0x5555555551b9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 670, line 87: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <Show_Row.Show_Row_Hex+14>:    call   0x555555555060 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
* rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551be     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x0` and is now `0x7fffffffe601`. `rdi` was `0x555555558046` and is now `0x7fffffffe5d0`. `rip` was `0x5555555551b9` and is now `0x5555555551be`. The instruction is 5 bytes long (`e8 a2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 81 of 670, line 88: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x5555555551be <Show_Row.Show_Row_Hex+19>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551c1     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `r12d` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `r12` was `0x5` and is now `0x6`. `rip` was `0x5555555551be` and is now `0x5555555551c1`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 670, line 89: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x5555555551c1 <Show_Row.Show_Row_Hex+22>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551c5     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `cmp` compares `r12d`, which holds `6`, with the number `8`. Secretly it subtracts: 6 − 8 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551c1` and is now `0x5555555551c5`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 670, line 90: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <Show_Row.Show_Row_Hex+26>:    jl     0x5555555551ab <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551ab     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Hex`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551c5` and is now `0x5555555551ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 670, line 84: `lea rdi, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Row.Show_Row_Hex>:    lea    rdi,[rip+0x2e94]        # 0x555555558046
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b2     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558046` goes into `rdi`. This is the address of `Form_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe5d0` and is now `0x555555558046`. `rip` was `0x5555555551ab` and is now `0x5555555551b2`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 670, line 85: `movzx esi, byte [rbx+r12]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Row.Show_Row_Hex+7>:    movzx  esi,BYTE PTR [rbx+r12*1]
(gdb) x/1xb 0x55555555806e
0x55555555806e:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b7     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/1xb 0x55555555806e
0x55555555806e:    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558068` and `r12` holds `6`. It calculates `rbx+r12` and gets `0x55555555806e`. That is the place that we call `Text_No+34`. It takes the small number `0` from the memory at `[rbx+r12]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe601` and is now `0x0`. `rip` was `0x5555555551b2` and is now `0x5555555551b7`. The instruction is 5 bytes long (`42 0f b6 34 23`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555806e` (`Text_No+34`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 86 of 670, line 86: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <Show_Row.Show_Row_Hex+12>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b9     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x5555555551b7` and is now `0x5555555551b9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 670, line 87: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <Show_Row.Show_Row_Hex+14>:    call   0x555555555060 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551be     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x0` and is now `0x7fffffffe601`. `rdi` was `0x555555558046` and is now `0x7fffffffe5d0`. `rip` was `0x5555555551b9` and is now `0x5555555551be`. The instruction is 5 bytes long (`e8 a2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 88 of 670, line 88: `inc r12d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x5555555551be <Show_Row.Show_Row_Hex+19>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7                7                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551c1     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `r12d` held `6`. `inc` adds 1, and now it holds `7`.
- **Registers:**  `r12` was `0x6` and is now `0x7`. `rip` was `0x5555555551be` and is now `0x5555555551c1`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 670, line 89: `cmp r12d, ROW`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x5555555551c1 <Show_Row.Show_Row_Hex+22>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7                7                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551c5     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `cmp` compares `r12d`, which holds `7`, with the number `8`. Secretly it subtracts: 7 − 8 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551c1` and is now `0x5555555551c5`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 670, line 90: `jl .Show_Row_Hex`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <Show_Row.Show_Row_Hex+26>:    jl     0x5555555551ab <Show_Row.Show_Row_Hex>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7                7                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551ab     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Row_Hex`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551c5` and is now `0x5555555551ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 670, line 84: `lea rdi, [Form_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Row.Show_Row_Hex>:    lea    rdi,[rip+0x2e94]        # 0x555555558046
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558068     93824992247912         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7                7                      es     0x0                0
  rsi 0x7fffffffe601     140737488348673        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558046     93824992247878         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557d98     93824992247192         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x5555555551b2     <Show_Row.Show_Row_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000001    0x0000000000000000
0x7fffffffe7c0:    0x0000555555559010    0x000055555555529d
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558046` goes into `rdi`. This is the address of `Form_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe5d0` and is now `0x555555558046`. `rip` was `0x5555555551ab` and is now `0x5555555551b2`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 91 of the 670 steps of `hexdump`.** You find all of them in the extra book [40-files.pdf](../textbook/steps/40-files.pdf).

---

## More Programs

The extra book [40-files.pdf](../textbook/steps/40-files.pdf) shows the steps of the other programs of this chapter, too: `best` (117), `broken` (30), `copy` (123), `fixed` (32), `level` (530), `order` (15), `words` (734).

[Back to Week 54](WEEK054.md)
