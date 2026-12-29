# Week 52a: Every Line and Every Step in GDB

This is the second notebook of [Week 52](WEEK052.md), *Build Your Own Heap: A Tiny Allocator and a Label on Every Room*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `line.asm`: the source code

```nasm
;
; FILE: line.asm
;
; DESCRIPTION:
; A tiny heap that only moves on.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

SIZE                          equ 256                           ; bytes of the big block

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Used:
  dd        0                                                   ; bytes that are used already
Text:
  db        "%3d bytes: place %d", 10, 0                        ; line for one room

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Block:
  resb      SIZE                                                ; the big block

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a room from the big block.
;
; @details It only moves one address on. Every room begins at a multiple of 16.
;
; @param   edi  how many bytes
; @retval  rax  address of the room, or 0 if the block is full
;
Give:
.Give_Round:
  lea       eax, [rdi+15]                                       ; expect a rest
  and       eax, ~15                                            ; round up to a multiple of 16
  mov       r10d, [Used]                                        ; load how much is used
  add       eax, r10d                                           ; add the new room
  cmp       eax, SIZE                                           ; does it fit?
  ja        .Give_Full                                          ; no, the block is full
  mov       [Used], eax                                         ; keep the new end
  lea       rax, [Block]                                        ; load address of the block
  add       rax, r10                                            ; the room begins at the old end
  ret                                                           ; return to caller
.Give_Full:
  xor       eax, eax                                            ; there is no room
  ret                                                           ; return to caller

;
; @brief   Asks for a room and shows where it lies.
;
; @details -1 means that there was none.
;
; @param   edi  how many bytes
; @retval  rax  address of the room
;
Show_Room:
.Show_Room_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       ebx, edi                                            ; keep the size
  call      Give                                                ; ask for a room
  mov       r12, rax                                            ; keep the address
  mov       edx, -1                                             ; expect that there is none
  cmp       r12, 0                                              ; is there one?
  je        .Show_Room_Show                                     ; no, show it
  lea       r10, [Block]                                        ; load address of the block
  sub       rax, r10                                            ; how far is it from the start?
  mov       edx, eax                                            ; load the place
.Show_Room_Show:
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the size
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  mov       rax, r12                                            ; load the address
.Show_Room_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks for four rooms.
;
; @details The last wish is too large for the rest.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, 10                                             ; load the size
  call      Show_Room                                           ; ask for a room
  mov       edi, 40                                             ; load the size
  call      Show_Room                                           ; ask for a room
  mov       edi, 100                                            ; load the size
  call      Show_Room                                           ; ask for a room
  mov       edi, 200                                            ; load the size
  call      Show_Room                                           ; ask for a room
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
| 18       | `SIZE equ 256`                                            | It gives a number a name: `SIZE` means `256` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Used:`                                                   | A name for the memory that follows. In the code, `Used` is the address of its first byte, and `[Used]` is what lies there. |
| 26       | `dd 0`                                                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "%3d bytes: place %d", 10, 0`                         | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 35       | `alignb 16`                                               | It leaves bytes empty until the address is divisible by 16.  |
| 36       | `Block:`                                                  | A name for the memory that follows. In the code, `Block` is the address of its first byte, and `[Block]` is what lies there. |
| 37       | `resb SIZE`                                               | It reserves room in memory: `SIZE` times 1 byte. It is 0 when the program starts. |
| 43       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 53       | `Give:`                                                   | The function `Give` begins here. What it does: Gives a room from the big block. |
| 54       | `.Give_Round:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Round`. |
| 55       | `lea eax, [rdi+15]`                                       | It works out the address in `rdi` plus 15 and puts this address into `eax`. It only calculates: it does not read the memory. No flag changes. |
| 56       | `and eax, ~15`                                            | It keeps the bits of `eax` where the number `~15` also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 57       | `mov r10d, [Used]`                                        | It goes to the memory at the place that is called `Used`, reads 4 bytes and copies them into `r10d`. The memory keeps its number. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 58       | `add eax, r10d`                                           | It adds the number in `r10d` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 59       | `cmp eax, SIZE`                                           | It compares the number in `eax` (4 bytes) with the number `SIZE` (that is 256). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 60       | `ja .Give_Full`                                           | It asks: was the first number above the second, without a sign? The flags know it: yes means CF is 0 and ZF is 0. If yes, the program goes on at `.Give_Full`. If no, it simply goes on with the next line. |
| 61       | `mov [Used], eax`                                         | It copies the number in `eax` into the memory at the place that is called `Used` (4 bytes). The old number there is gone. No flag changes. |
| 62       | `lea rax, [Block]`                                        | It works out the address of `Block` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `add rax, r10`                                            | It adds the number in `r10` to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 64       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 65       | `.Give_Full:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Full`. |
| 66       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 67       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 77       | `Show_Room:`                                              | The function `Show_Room` begins here. What it does: Asks for a room and shows where it lies. |
| 78       | `.Show_Room_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Room_Push_Registers`. |
| 79       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 80       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 81       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 82       | `mov ebx, edi`                                            | It copies the number in `edi` into `ebx`. `edi` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 83       | `call Give`                                               | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Gives a room from the big block. |
| 84       | `mov r12, rax`                                            | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 85       | `mov edx, -1`                                             | It puts the number -1 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 86       | `cmp r12, 0`                                              | It compares the number in `r12` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 87       | `je .Show_Room_Show`                                      | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Show_Room_Show`. If no, it simply goes on with the next line. |
| 88       | `lea r10, [Block]`                                        | It works out the address of `Block` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 89       | `sub rax, r10`                                            | It subtracts the number in `r10` from `rax` (8 bytes). The difference stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 90       | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 91       | `.Show_Room_Show:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Room_Show`. |
| 92       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 94       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 95       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 96       | `mov rax, r12`                                            | It copies the number in `r12` into `rax`. `r12` keeps its number, the old number in `rax` is gone. No flag changes. |
| 97       | `.Show_Room_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Room_Pop_Registers`. |
| 98       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 99       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 100      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 101      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 111      | `main:`                                                   | The function `main` begins here. What it does: Asks for four rooms. |
| 112      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 113      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 114      | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 115      | `call Show_Room`                                          | It calls the function `Show_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Room`. When `Show_Room` is done, its `ret` comes back to the next line. What `Show_Room` does: Asks for a room and shows where it lies. |
| 116      | `mov edi, 40`                                             | It puts the number 40 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 117      | `call Show_Room`                                          | It calls the function `Show_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Room`. When `Show_Room` is done, its `ret` comes back to the next line. What `Show_Room` does: Asks for a room and shows where it lies. |
| 118      | `mov edi, 100`                                            | It puts the number 100 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 119      | `call Show_Room`                                          | It calls the function `Show_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Room`. When `Show_Room` is done, its `ret` comes back to the next line. What `Show_Room` does: Asks for a room and shows where it lies. |
| 120      | `mov edi, 200`                                            | It puts the number 200 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 121      | `call Show_Room`                                          | It calls the function `Show_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Room`. When `Show_Room` is done, its `ret` comes back to the next line. What `Show_Room` does: Asks for a room and shows where it lies. |
| 122      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 123      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 124      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 125      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 131      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `line` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK052
$ nasm -f elf64 line.asm
$ gcc line.o -o line
$ gdb -q ./line
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00005555555551ae in main ()
(gdb) x/i $rip
=> 0x5555555551ae <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 52 line
```

#### Step 1 of 131, line 113: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ae <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551b2     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 − 8 = 0x7fffffffe9c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551ae` and is now `0x5555555551b2`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 131, line 114: `mov edi, 10`

*load the size*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <main+4>:    mov    edi,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551b7     <main+9>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0xa`. `rip` was `0x5555555551b2` and is now `0x5555555551b7`. The instruction is 5 bytes long (`bf 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 131, line 115: `call Show_Room`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <main+9>:    call   0x55555555516b <Show_Room.Show_Room_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555516b     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551bc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551ae    0x00007fffffffea30
(gdb) x/25xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551bc`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551b7` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `bc 51 55 55 55 55 00 00`. As a number that is `0x5555555551bc`.

#### Step 4 of 131, line 79: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555516b <Show_Room.Show_Room_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
(gdb) x/25xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555516b` and is now `0x55555555516c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 5 of 131, line 80: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_Room.Show_Room_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555516e     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551bc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/25xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 6 of 131, line 81: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_Room.Show_Room_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555172     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x55555555516e` and is now `0x555555555172`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 7 of 131, line 82: `mov ebx, edi`

*keep the size*

```text
(gdb) x/i $rip
=> 0x555555555172 <Show_Room.Show_Room_Push_Registers+7>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is 10 (in hex `0xa`). Before, `ebx` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0xa`. `rip` was `0x555555555172` and is now `0x555555555174`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 131, line 83: `call Give`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x555555555174 <Show_Room.Show_Room_Push_Registers+9>:    call   0x555555555140 <Give.Give_Round>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Give.Give_Round>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551bc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555179`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Give`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555174` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `79 51 55 55 55 55 00 00`. As a number that is `0x555555555179`.

#### Step 9 of 131, line 55: `lea eax, [rdi+15]`

*expect a rest*

```text
(gdb) x/i $rip
=> 0x555555555140 <Give.Give_Round>:    lea    eax,[rdi+0xf]
(gdb) stepi
(gdb) info registers
* rax 0x19               25                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555143     <Give.Give_Round+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551bc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rdi` holds 10 (in hex `0xa`). The result 25 (in hex `0x19`) goes into `eax`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x19`. `rip` was `0x555555555140` and is now `0x555555555143`. The instruction is 3 bytes long (`8d 47 0f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 131, line 56: `and eax, ~15`

*round up to a multiple of 16*

```text
(gdb) x/i $rip
=> 0x555555555143 <Give.Give_Round+3>:    and    eax,0xfffffff0
(gdb) stepi
(gdb) info registers
* rax 0x10               16                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555146     <Give.Give_Round+6>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551bc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0001 1001 first1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0001 0000 result = 16`
- **Registers:**  `rax` was `0x19` and is now `0x10`. `rip` was `0x555555555143` and is now `0x555555555146`. The instruction is 3 bytes long (`83 e0 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 131, line 57: `mov r10d, [Used]`

*load how much is used*

```text
(gdb) x/i $rip
=> 0x555555555146 <Give.Give_Round+6>:    mov    r10d,DWORD PTR [rip+0x2ec3]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555514d     <Give.Give_Round+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551bc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/4xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00
(gdb) x/25xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Used`. It copies 4 bytes from the memory at `[Used]` into `r10d`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[Used]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555146` and is now `0x55555555514d`. The instruction is 7 bytes long (`44 8b 15 c3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Used`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 12 of 131, line 58: `add eax, r10d`

*add the new room*

```text
(gdb) x/i $rip
=> 0x55555555514d <Give.Give_Round+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555150     <Give.Give_Round+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551bc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `eax` held 16 (in hex `0x10`). `r10d` holds `0`. The processor calculates 16 + 0 = 16 and puts the result into `eax`.
- **Registers:**  `rip` was `0x55555555514d` and is now `0x555555555150`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 131, line 59: `cmp eax, SIZE`

*does it fit?*

```text
(gdb) x/i $rip
=> 0x555555555150 <Give.Give_Round+16>:    cmp    eax,0x100
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555155     <Give.Give_Round+21>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551bc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `cmp` compares `eax`, which holds 16 (in hex `0x10`), with the number 256 (in hex `0x100`). Secretly it subtracts: 16 − 256 = -240. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555150` and is now `0x555555555155`. The instruction is 5 bytes long (`3d 00 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 131, line 60: `ja .Give_Full`

*no, the block is full*

```text
(gdb) x/i $rip
=> 0x555555555155 <Give.Give_Round+21>:    ja     0x555555555168 <Give.Give_Full>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555157     <Give.Give_Round+23>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551bc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`77 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 131, line 61: `mov [Used], eax`

*keep the new end*

```text
(gdb) x/i $rip
=> 0x555555555157 <Give.Give_Round+23>:    mov    DWORD PTR [rip+0x2eb3],eax        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555515d     <Give.Give_Round+29>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551bc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/4xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Used`. It copies 4 bytes from `eax` into the memory at `[Used]`. The number is 16 (in hex `0x10`). Before, the memory at `[Used]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515d`. The instruction is 6 bytes long (`89 05 b3 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Used`) were `00 00 00 00` and are now `10 00 00 00`. The lowest byte stands first. As a number that is 16 (in hex `0x10`).

#### Step 16 of 131, line 62: `lea rax, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x55555555515d <Give.Give_Round+29>:    lea    rax,[rip+0x2edc]        # 0x555555558040
(gdb) stepi
(gdb) info registers
* rax 0x555555558040     93824992247872         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555164     <Give.Give_Round+36>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551bc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rax`. This is the address of `Text+44`.
- **Registers:**  `rax` was `0x10` and is now `0x555555558040`. `rip` was `0x55555555515d` and is now `0x555555555164`. The instruction is 7 bytes long (`48 8d 05 dc 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 131, line 63: `add rax, r10`

*the room begins at the old end*

```text
(gdb) x/i $rip
=> 0x555555555164 <Give.Give_Round+36>:    add    rax,r10
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555167     <Give.Give_Round+39>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551bc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rax` held `0x555555558040`. `r10` holds `0`. The processor calculates 0x555555558040 + 0 = 0x555555558040 and puts the result into `rax`.
- **Registers:**  `rip` was `0x555555555164` and is now `0x555555555167`. The instruction is 3 bytes long (`4c 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 131, line 64: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555167 <Give.Give_Round+39>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555179     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555179`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555167` and is now `0x555555555179`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `79 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 19 of 131, line 84: `mov r12, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_Room.Show_Room_Push_Registers+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960      * r12 0x555555558040     93824992247872         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517c     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x555555558040`. Before, `r12` held `0x7fffffffeaf8`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x555555558040`. `rip` was `0x555555555179` and is now `0x55555555517c`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 131, line 85: `mov edx, -1`

*expect that there is none*

```text
(gdb) x/i $rip
=> 0x55555555517c <Show_Room.Show_Room_Push_Registers+17>:    mov    edx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0xffffffff         4294967295             r12 0x555555558040     93824992247872         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555181     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It puts the number `0xffffffff` into `edx`. That fills 4 bytes. Before, `edx` held `0xffffeb08` (with a sign that is -5368). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0xffffffff`. `rip` was `0x55555555517c` and is now `0x555555555181`. The instruction is 5 bytes long (`ba ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 131, line 86: `cmp r12, 0`

*is there one?*

```text
(gdb) x/i $rip
=> 0x555555555181 <Show_Room.Show_Room_Push_Registers+22>:    cmp    r12,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x555555558040     93824992247872         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555185     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `cmp` compares `r12`, which holds `0x555555558040`, with the number `0`. Secretly it subtracts: 0x555555558040 − 0 = 0x555555558040. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555181` and is now `0x555555555185`. The instruction is 4 bytes long (`49 83 fc 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 131, line 87: `je .Show_Room_Show`

*no, show it*

```text
(gdb) x/i $rip
=> 0x555555555185 <Show_Room.Show_Room_Push_Registers+26>:    je     0x555555555193 <Show_Room.Show_Room_Show>
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x555555558040     93824992247872         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555187     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555185` and is now `0x555555555187`. The instruction is 2 bytes long (`74 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 131, line 88: `lea r10, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x555555555187 <Show_Room.Show_Room_Push_Registers+28>:    lea    r10,[rip+0x2eb2]        # 0x555555558040
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                   * r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x555555558040     93824992247872         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518e     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `r10`. This is the address of `Text+44`.
- **Registers:**  `r10` was `0x0` and is now `0x555555558040`. `rip` was `0x555555555187` and is now `0x55555555518e`. The instruction is 7 bytes long (`4c 8d 15 b2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 131, line 89: `sub rax, r10`

*how far is it from the start?*

```text
(gdb) x/i $rip
=> 0x55555555518e <Show_Room.Show_Room_Push_Registers+35>:    sub    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x555555558040     93824992247872         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555191     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rax` held `0x555555558040`. `r10` holds `0x555555558040`. The processor calculates 0x555555558040 − 0x555555558040 = 0 and puts the result into `rax`.
- **Registers:**  `rax` was `0x555555558040` and is now `0x0`. `rip` was `0x55555555518e` and is now `0x555555555191`. The instruction is 3 bytes long (`4c 29 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 131, line 90: `mov edx, eax`

*load the place*

```text
(gdb) x/i $rip
=> 0x555555555191 <Show_Room.Show_Room_Push_Registers+38>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x0                0                      r12 0x555555558040     93824992247872         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555193     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0`. Before, `edx` held `0xffffffff` (with a sign that is -1). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0xffffffff` and is now `0x0`. `rip` was `0x555555555191` and is now `0x555555555193`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 131, line 92: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555193 <Show_Room.Show_Room_Show>:    lea    rdi,[rip+0x2e7a]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x555555558040     93824992247872         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519a     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0xa` and is now `0x555555558014`. `rip` was `0x555555555193` and is now `0x55555555519a`. The instruction is 7 bytes long (`48 8d 3d 7a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 131, line 93: `mov esi, ebx`

*load the size*

```text
(gdb) x/i $rip
=> 0x55555555519a <Show_Room.Show_Room_Show+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x555555558040     93824992247872         es     0x0                0
* rsi 0xa                10                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519c     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is 10 (in hex `0xa`). Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0xa`. `rip` was `0x55555555519a` and is now `0x55555555519c`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 131, line 94: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555519c <Show_Room.Show_Room_Show+9>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x555555558040     93824992247872         es     0x0                0
  rsi 0xa                10                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519e     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555519c` and is now `0x55555555519e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 131, line 95: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555519e <Show_Room.Show_Room_Show+11>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                   * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558040     93824992247872         es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a3     <Show_Room.Show_Roo…   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rcx` was `0x555555557dc0` and is now `0x0`. `rsi` was `0xa` and is now `0x2`. `rdi` was `0x555555558014` and is now `0x7fffffffe7c0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x555555558040` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555519e` and is now `0x5555555551a3`. The instruction is 5 bytes long (`e8 8d fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 131, line 96: `mov rax, r12`

*load the address*

```text
(gdb) x/i $rip
=> 0x5555555551a3 <Show_Room.Show_Room_Show+16>:    mov    rax,r12
(gdb) stepi
(gdb) info registers
* rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558040     93824992247872         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a6     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 8 bytes from `r12` into `rax`. The number is `0x555555558040`. Before, `rax` held 19 (in hex `0x13`). That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x13` and is now `0x555555558040`. `rip` was `0x5555555551a3` and is now `0x5555555551a6`. The instruction is 3 bytes long (`4c 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 131, line 98: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <Show_Room.Show_Room_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558040     93824992247872         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551aa     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551bc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551a6` and is now `0x5555555551aa`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 32 of 131, line 99: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551aa <Show_Room.Show_Room_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ac     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551bc
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x555555558040` and is now `0x7fffffffeaf8`. `rip` was `0x5555555551aa` and is now `0x5555555551ac`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 33 of 131, line 100: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ac <Show_Room.Show_Room_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551ad     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551bc    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551ae    0x00007fffffffea30
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0xa` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551ac` and is now `0x5555555551ad`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 34 of 131, line 101: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551ad <Show_Room.Show_Room_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551bc     <main+14>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551bc`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551ad` and is now `0x5555555551bc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `bc 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 35 of 131, line 116: `mov edi, 40`

*load the size*

```text
(gdb) x/i $rip
=> 0x5555555551bc <main+14>:    mov    edi,0x28
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551c1     <main+19>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It puts the number 40 (in hex `0x28`) into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7c0` (with a sign that is -6208). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x28`. `rip` was `0x5555555551bc` and is now `0x5555555551c1`. The instruction is 5 bytes long (`bf 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 131, line 117: `call Show_Room`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x5555555551c1 <main+19>:    call   0x55555555516b <Show_Room.Show_Room_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555516b     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551c6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551ae    0x00007fffffffea30
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551c6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551c1` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `c6 51 55 55 55 55 00 00`. As a number that is `0x5555555551c6`.

#### Step 37 of 131, line 79: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555516b <Show_Room.Show_Room_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555516b` and is now `0x55555555516c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 38 of 131, line 80: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_Room.Show_Room_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555516e     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551c6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 39 of 131, line 81: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_Room.Show_Room_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555172     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x55555555516e` and is now `0x555555555172`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 40 of 131, line 82: `mov ebx, edi`

*keep the size*

```text
(gdb) x/i $rip
=> 0x555555555172 <Show_Room.Show_Room_Push_Registers+7>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
* rbx 0x28               40                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is 40 (in hex `0x28`). Before, `ebx` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x28`. `rip` was `0x555555555172` and is now `0x555555555174`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 131, line 83: `call Give`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x555555555174 <Show_Room.Show_Room_Push_Registers+9>:    call   0x555555555140 <Give.Give_Round>
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Give.Give_Round>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551c6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555179`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Give`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555174` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `79 51 55 55 55 55 00 00`. As a number that is `0x555555555179`.

#### Step 42 of 131, line 55: `lea eax, [rdi+15]`

*expect a rest*

```text
(gdb) x/i $rip
=> 0x555555555140 <Give.Give_Round>:    lea    eax,[rdi+0xf]
(gdb) stepi
(gdb) info registers
* rax 0x37               55                     r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555143     <Give.Give_Round+3>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551c6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rdi` holds 40 (in hex `0x28`). The result 55 (in hex `0x37`) goes into `eax`.
- **Registers:**  `rax` was `0x555555558040` and is now `0x37`. `rip` was `0x555555555140` and is now `0x555555555143`. The instruction is 3 bytes long (`8d 47 0f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 131, line 56: `and eax, ~15`

*round up to a multiple of 16*

```text
(gdb) x/i $rip
=> 0x555555555143 <Give.Give_Round+3>:    and    eax,0xfffffff0
(gdb) stepi
(gdb) info registers
* rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555146     <Give.Give_Round+6>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551c6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0011 0111 first1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0011 0000 result = 48`
- **Registers:**  `rax` was `0x37` and is now `0x30`. `rip` was `0x555555555143` and is now `0x555555555146`. The instruction is 3 bytes long (`83 e0 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 131, line 57: `mov r10d, [Used]`

*load how much is used*

```text
(gdb) x/i $rip
=> 0x555555555146 <Give.Give_Round+6>:    mov    r10d,DWORD PTR [rip+0x2ec3]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                   * r10 0x10               16                     ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555514d     <Give.Give_Round+13>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551c6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/4xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Used`. It copies 4 bytes from the memory at `[Used]` into `r10d`. The number is 16 (in hex `0x10`). Before, `r10d` held 4112 (in hex `0x1010`). That old number is gone now. The memory at `[Used]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x1010` and is now `0x10`. `rip` was `0x555555555146` and is now `0x55555555514d`. The instruction is 7 bytes long (`44 8b 15 c3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Used`): `10 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 16 (in hex `0x10`).

#### Step 45 of 131, line 58: `add eax, r10d`

*add the new room*

```text
(gdb) x/i $rip
=> 0x55555555514d <Give.Give_Round+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x40               64                     r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x10               16                     ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555150     <Give.Give_Round+16>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551c6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `eax` held 48 (in hex `0x30`). `r10d` holds 16 (in hex `0x10`). The processor calculates 48 + 16 = 64 and puts the result into `eax`.
- **Registers:**  `rax` was `0x30` and is now `0x40`. `rip` was `0x55555555514d` and is now `0x555555555150`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 131, line 59: `cmp eax, SIZE`

*does it fit?*

```text
(gdb) x/i $rip
=> 0x555555555150 <Give.Give_Round+16>:    cmp    eax,0x100
(gdb) stepi
(gdb) info registers
  rax 0x40               64                     r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x10               16                     ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555155     <Give.Give_Round+21>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551c6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `cmp` compares `eax`, which holds 64 (in hex `0x40`), with the number 256 (in hex `0x100`). Secretly it subtracts: 64 − 256 = -192. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555150` and is now `0x555555555155`. The instruction is 5 bytes long (`3d 00 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 131, line 60: `ja .Give_Full`

*no, the block is full*

```text
(gdb) x/i $rip
=> 0x555555555155 <Give.Give_Round+21>:    ja     0x555555555168 <Give.Give_Full>
(gdb) stepi
(gdb) info registers
  rax 0x40               64                     r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x10               16                     ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555157     <Give.Give_Round+23>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551c6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`77 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 131, line 61: `mov [Used], eax`

*keep the new end*

```text
(gdb) x/i $rip
=> 0x555555555157 <Give.Give_Round+23>:    mov    DWORD PTR [rip+0x2eb3],eax        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x10    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x40               64                     r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x10               16                     ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555515d     <Give.Give_Round+29>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551c6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/4xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Used`. It copies 4 bytes from `eax` into the memory at `[Used]`. The number is 64 (in hex `0x40`). Before, the memory at `[Used]` held 16 (in hex `0x10`). That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515d`. The instruction is 6 bytes long (`89 05 b3 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Used`) were `10 00 00 00` and are now `40 00 00 00`. The lowest byte stands first. As a number that is 64 (in hex `0x40`).

#### Step 49 of 131, line 62: `lea rax, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x55555555515d <Give.Give_Round+29>:    lea    rax,[rip+0x2edc]        # 0x555555558040
(gdb) stepi
(gdb) info registers
* rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x10               16                     ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555164     <Give.Give_Round+36>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551c6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rax`. This is the address of `Text+44`.
- **Registers:**  `rax` was `0x40` and is now `0x555555558040`. `rip` was `0x55555555515d` and is now `0x555555555164`. The instruction is 7 bytes long (`48 8d 05 dc 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 131, line 63: `add rax, r10`

*the room begins at the old end*

```text
(gdb) x/i $rip
=> 0x555555555164 <Give.Give_Round+36>:    add    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x10               16                     ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555167     <Give.Give_Round+39>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551c6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rax` held `0x555555558040`. `r10` holds 16 (in hex `0x10`). The processor calculates 0x555555558040 + 16 = 0x555555558050 and puts the result into `rax`.
- **Registers:**  `rax` was `0x555555558040` and is now `0x555555558050`. `rip` was `0x555555555164` and is now `0x555555555167`. The instruction is 3 bytes long (`4c 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 131, line 64: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555167 <Give.Give_Round+39>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x10               16                     ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555179     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555179`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555167` and is now `0x555555555179`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `79 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 131, line 84: `mov r12, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_Room.Show_Room_Push_Registers+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x10               16                     ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x555555558050     93824992247888         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517c     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x555555558050`. Before, `r12` held `0x7fffffffeaf8`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x555555558050`. `rip` was `0x555555555179` and is now `0x55555555517c`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 131, line 85: `mov edx, -1`

*expect that there is none*

```text
(gdb) x/i $rip
=> 0x55555555517c <Show_Room.Show_Room_Push_Registers+17>:    mov    edx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x10               16                     ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0xffffffff         4294967295             r12 0x555555558050     93824992247888         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555181     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It puts the number `0xffffffff` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xffffffff`. `rip` was `0x55555555517c` and is now `0x555555555181`. The instruction is 5 bytes long (`ba ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 131, line 86: `cmp r12, 0`

*is there one?*

```text
(gdb) x/i $rip
=> 0x555555555181 <Show_Room.Show_Room_Push_Registers+22>:    cmp    r12,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x10               16                     ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x555555558050     93824992247888         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555185     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `cmp` compares `r12`, which holds `0x555555558050`, with the number `0`. Secretly it subtracts: 0x555555558050 − 0 = 0x555555558050. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555181` and is now `0x555555555185`. The instruction is 4 bytes long (`49 83 fc 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 131, line 87: `je .Show_Room_Show`

*no, show it*

```text
(gdb) x/i $rip
=> 0x555555555185 <Show_Room.Show_Room_Push_Registers+26>:    je     0x555555555193 <Show_Room.Show_Room_Show>
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x10               16                     ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x555555558050     93824992247888         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555187     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555185` and is now `0x555555555187`. The instruction is 2 bytes long (`74 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 131, line 88: `lea r10, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x555555555187 <Show_Room.Show_Room_Push_Registers+28>:    lea    r10,[rip+0x2eb2]        # 0x555555558040
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                   * r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x555555558050     93824992247888         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518e     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `r10`. This is the address of `Text+44`.
- **Registers:**  `r10` was `0x10` and is now `0x555555558040`. `rip` was `0x555555555187` and is now `0x55555555518e`. The instruction is 7 bytes long (`4c 8d 15 b2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 131, line 89: `sub rax, r10`

*how far is it from the start?*

```text
(gdb) x/i $rip
=> 0x55555555518e <Show_Room.Show_Room_Push_Registers+35>:    sub    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x555555558050     93824992247888         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555191     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rax` held `0x555555558050`. `r10` holds `0x555555558040`. The processor calculates 0x555555558050 − 0x555555558040 = 16 and puts the result into `rax`.
- **Registers:**  `rax` was `0x555555558050` and is now `0x10`. `rip` was `0x55555555518e` and is now `0x555555555191`. The instruction is 3 bytes long (`4c 29 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 131, line 90: `mov edx, eax`

*load the place*

```text
(gdb) x/i $rip
=> 0x555555555191 <Show_Room.Show_Room_Push_Registers+38>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x10               16                     r12 0x555555558050     93824992247888         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555193     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 16 (in hex `0x10`). Before, `edx` held `0xffffffff` (with a sign that is -1). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0xffffffff` and is now `0x10`. `rip` was `0x555555555191` and is now `0x555555555193`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 131, line 92: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555193 <Show_Room.Show_Room_Show>:    lea    rdi,[rip+0x2e7a]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x10               16                     r12 0x555555558050     93824992247888         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519a     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x28` and is now `0x555555558014`. `rip` was `0x555555555193` and is now `0x55555555519a`. The instruction is 7 bytes long (`48 8d 3d 7a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 131, line 93: `mov esi, ebx`

*load the size*

```text
(gdb) x/i $rip
=> 0x55555555519a <Show_Room.Show_Room_Show+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x10               16                     r12 0x555555558050     93824992247888         es     0x0                0
* rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519c     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is 40 (in hex `0x28`). Before, `esi` held `2`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2` and is now `0x28`. `rip` was `0x55555555519a` and is now `0x55555555519c`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 131, line 94: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555519c <Show_Room.Show_Room_Show+9>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x10               16                     r12 0x555555558050     93824992247888         es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519e     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 16 (in hex `0x10`).
- **Registers:**  `rax` was `0x10` and is now `0x0`. `rip` was `0x55555555519c` and is now `0x55555555519e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 131, line 95: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555519e <Show_Room.Show_Room_Show+11>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                   * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x555555558050     93824992247888         es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a3     <Show_Room.Show_Roo…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rdx` was `0x10` and is now `0x0`. `rsi` was `0x28` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558014` and is now `0x7fffffffe7c0`. `r8` was `0xa` and is now `0x0`. `r10` was `0x555555558040` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555519e` and is now `0x5555555551a3`. The instruction is 5 bytes long (`e8 8d fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 131, line 96: `mov rax, r12`

*load the address*

```text
(gdb) x/i $rip
=> 0x5555555551a3 <Show_Room.Show_Room_Show+16>:    mov    rax,r12
(gdb) stepi
(gdb) info registers
* rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558050     93824992247888         es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a6     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 8 bytes from `r12` into `rax`. The number is `0x555555558050`. Before, `rax` held 20 (in hex `0x14`). That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x14` and is now `0x555555558050`. `rip` was `0x5555555551a3` and is now `0x5555555551a6`. The instruction is 3 bytes long (`4c 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 131, line 98: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <Show_Room.Show_Room_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558050     93824992247888         es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551aa     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551c6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551a6` and is now `0x5555555551aa`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 65 of 131, line 99: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551aa <Show_Room.Show_Room_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x28               40                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ac     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551c6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x555555558050` and is now `0x7fffffffeaf8`. `rip` was `0x5555555551aa` and is now `0x5555555551ac`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 66 of 131, line 100: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ac <Show_Room.Show_Room_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551ad     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551c6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551ae    0x00007fffffffea30
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x28` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551ac` and is now `0x5555555551ad`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 67 of 131, line 101: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551ad <Show_Room.Show_Room_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551c6     <main+24>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551c6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551ad` and is now `0x5555555551c6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `c6 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 68 of 131, line 118: `mov edi, 100`

*load the size*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <main+24>:    mov    edi,0x64
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551cb     <main+29>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It puts the number 100 (in hex `0x64`) into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7c0` (with a sign that is -6208). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x64`. `rip` was `0x5555555551c6` and is now `0x5555555551cb`. The instruction is 5 bytes long (`bf 64 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 131, line 119: `call Show_Room`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x5555555551cb <main+29>:    call   0x55555555516b <Show_Room.Show_Room_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555516b     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551d0    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551ae    0x00007fffffffea30
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551d0`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551cb` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `d0 51 55 55 55 55 00 00`. As a number that is `0x5555555551d0`.

#### Step 70 of 131, line 79: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555516b <Show_Room.Show_Room_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555516b` and is now `0x55555555516c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 71 of 131, line 80: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_Room.Show_Room_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555516e     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551d0    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 72 of 131, line 81: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_Room.Show_Room_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555172     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x55555555516e` and is now `0x555555555172`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 73 of 131, line 82: `mov ebx, edi`

*keep the size*

```text
(gdb) x/i $rip
=> 0x555555555172 <Show_Room.Show_Room_Push_Registers+7>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
* rbx 0x64               100                    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is 100 (in hex `0x64`). Before, `ebx` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x64`. `rip` was `0x555555555172` and is now `0x555555555174`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 131, line 83: `call Give`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x555555555174 <Show_Room.Show_Room_Push_Registers+9>:    call   0x555555555140 <Give.Give_Round>
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Give.Give_Round>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551d0    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555179`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Give`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555174` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `79 51 55 55 55 55 00 00`. As a number that is `0x555555555179`.

#### Step 75 of 131, line 55: `lea eax, [rdi+15]`

*expect a rest*

```text
(gdb) x/i $rip
=> 0x555555555140 <Give.Give_Round>:    lea    eax,[rdi+0xf]
(gdb) stepi
(gdb) info registers
* rax 0x73               115                    r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555143     <Give.Give_Round+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551d0    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rdi` holds 100 (in hex `0x64`). The result 115 (in hex `0x73`) goes into `eax`.
- **Registers:**  `rax` was `0x555555558050` and is now `0x73`. `rip` was `0x555555555140` and is now `0x555555555143`. The instruction is 3 bytes long (`8d 47 0f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 131, line 56: `and eax, ~15`

*round up to a multiple of 16*

```text
(gdb) x/i $rip
=> 0x555555555143 <Give.Give_Round+3>:    and    eax,0xfffffff0
(gdb) stepi
(gdb) info registers
* rax 0x70               112                    r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555146     <Give.Give_Round+6>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551d0    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0111 0011 first1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0111 0000 result = 112`
- **Registers:**  `rax` was `0x73` and is now `0x70`. `rip` was `0x555555555143` and is now `0x555555555146`. The instruction is 3 bytes long (`83 e0 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 131, line 57: `mov r10d, [Used]`

*load how much is used*

```text
(gdb) x/i $rip
=> 0x555555555146 <Give.Give_Round+6>:    mov    r10d,DWORD PTR [rip+0x2ec3]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x70               112                    r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                  * r10 0x40               64                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555514d     <Give.Give_Round+13>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551d0    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/4xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Used`. It copies 4 bytes from the memory at `[Used]` into `r10d`. The number is 64 (in hex `0x40`). Before, `r10d` held `1`. That old number is gone now. The memory at `[Used]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x1` and is now `0x40`. `rip` was `0x555555555146` and is now `0x55555555514d`. The instruction is 7 bytes long (`44 8b 15 c3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Used`): `40 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 64 (in hex `0x40`).

#### Step 78 of 131, line 58: `add eax, r10d`

*add the new room*

```text
(gdb) x/i $rip
=> 0x55555555514d <Give.Give_Round+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0xb0               176                    r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x40               64                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555150     <Give.Give_Round+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551d0    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `eax` held 112 (in hex `0x70`). `r10d` holds 64 (in hex `0x40`). The processor calculates 112 + 64 = 176 and puts the result into `eax`.
- **Registers:**  `rax` was `0x70` and is now `0xb0`. `rip` was `0x55555555514d` and is now `0x555555555150`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 131, line 59: `cmp eax, SIZE`

*does it fit?*

```text
(gdb) x/i $rip
=> 0x555555555150 <Give.Give_Round+16>:    cmp    eax,0x100
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x40               64                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555155     <Give.Give_Round+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551d0    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `cmp` compares `eax`, which holds 176 (in hex `0xb0`), with the number 256 (in hex `0x100`). Secretly it subtracts: 176 − 256 = -80. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555150` and is now `0x555555555155`. The instruction is 5 bytes long (`3d 00 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 131, line 60: `ja .Give_Full`

*no, the block is full*

```text
(gdb) x/i $rip
=> 0x555555555155 <Give.Give_Round+21>:    ja     0x555555555168 <Give.Give_Full>
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x40               64                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555157     <Give.Give_Round+23>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551d0    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`77 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 131, line 61: `mov [Used], eax`

*keep the new end*

```text
(gdb) x/i $rip
=> 0x555555555157 <Give.Give_Round+23>:    mov    DWORD PTR [rip+0x2eb3],eax        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x40    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x40               64                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555515d     <Give.Give_Round+29>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551d0    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/4xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Used`. It copies 4 bytes from `eax` into the memory at `[Used]`. The number is 176 (in hex `0xb0`). Before, the memory at `[Used]` held 64 (in hex `0x40`). That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515d`. The instruction is 6 bytes long (`89 05 b3 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Used`) were `40 00 00 00` and are now `b0 00 00 00`. The lowest byte stands first. As a number that is 176 (in hex `0xb0`).

#### Step 82 of 131, line 62: `lea rax, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x55555555515d <Give.Give_Round+29>:    lea    rax,[rip+0x2edc]        # 0x555555558040
(gdb) stepi
(gdb) info registers
* rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x40               64                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555164     <Give.Give_Round+36>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551d0    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rax`. This is the address of `Text+44`.
- **Registers:**  `rax` was `0xb0` and is now `0x555555558040`. `rip` was `0x55555555515d` and is now `0x555555555164`. The instruction is 7 bytes long (`48 8d 05 dc 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 131, line 63: `add rax, r10`

*the room begins at the old end*

```text
(gdb) x/i $rip
=> 0x555555555164 <Give.Give_Round+36>:    add    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x40               64                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555167     <Give.Give_Round+39>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551d0    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rax` held `0x555555558040`. `r10` holds 64 (in hex `0x40`). The processor calculates 0x555555558040 + 64 = 0x555555558080 and puts the result into `rax`.
- **Registers:**  `rax` was `0x555555558040` and is now `0x555555558080`. `rip` was `0x555555555164` and is now `0x555555555167`. The instruction is 3 bytes long (`4c 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 131, line 64: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555167 <Give.Give_Round+39>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x40               64                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555179     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555179`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555167` and is now `0x555555555179`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `79 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 85 of 131, line 84: `mov r12, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_Room.Show_Room_Push_Registers+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x40               64                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517c     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x555555558080`. Before, `r12` held `0x7fffffffeaf8`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x555555558080`. `rip` was `0x555555555179` and is now `0x55555555517c`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 131, line 85: `mov edx, -1`

*expect that there is none*

```text
(gdb) x/i $rip
=> 0x55555555517c <Show_Room.Show_Room_Push_Registers+17>:    mov    edx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x40               64                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0xffffffff         4294967295             r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555181     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It puts the number `0xffffffff` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xffffffff`. `rip` was `0x55555555517c` and is now `0x555555555181`. The instruction is 5 bytes long (`ba ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 131, line 86: `cmp r12, 0`

*is there one?*

```text
(gdb) x/i $rip
=> 0x555555555181 <Show_Room.Show_Room_Push_Registers+22>:    cmp    r12,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x40               64                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555185     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `cmp` compares `r12`, which holds `0x555555558080`, with the number `0`. Secretly it subtracts: 0x555555558080 − 0 = 0x555555558080. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555181` and is now `0x555555555185`. The instruction is 4 bytes long (`49 83 fc 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 131, line 87: `je .Show_Room_Show`

*no, show it*

```text
(gdb) x/i $rip
=> 0x555555555185 <Show_Room.Show_Room_Push_Registers+26>:    je     0x555555555193 <Show_Room.Show_Room_Show>
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x40               64                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555187     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555185` and is now `0x555555555187`. The instruction is 2 bytes long (`74 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 131, line 88: `lea r10, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x555555555187 <Show_Room.Show_Room_Push_Registers+28>:    lea    r10,[rip+0x2eb2]        # 0x555555558040
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                  * r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518e     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `r10`. This is the address of `Text+44`.
- **Registers:**  `r10` was `0x40` and is now `0x555555558040`. `rip` was `0x555555555187` and is now `0x55555555518e`. The instruction is 7 bytes long (`4c 8d 15 b2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 131, line 89: `sub rax, r10`

*how far is it from the start?*

```text
(gdb) x/i $rip
=> 0x55555555518e <Show_Room.Show_Room_Push_Registers+35>:    sub    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x40               64                     r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555191     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rax` held `0x555555558080`. `r10` holds `0x555555558040`. The processor calculates 0x555555558080 − 0x555555558040 = 64 and puts the result into `rax`.
- **Registers:**  `rax` was `0x555555558080` and is now `0x40`. `rip` was `0x55555555518e` and is now `0x555555555191`. The instruction is 3 bytes long (`4c 29 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 131, line 90: `mov edx, eax`

*load the place*

```text
(gdb) x/i $rip
=> 0x555555555191 <Show_Room.Show_Room_Push_Registers+38>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x40               64                     r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x40               64                     r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555193     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 64 (in hex `0x40`). Before, `edx` held `0xffffffff` (with a sign that is -1). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0xffffffff` and is now `0x40`. `rip` was `0x555555555191` and is now `0x555555555193`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 131, line 92: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555193 <Show_Room.Show_Room_Show>:    lea    rdi,[rip+0x2e7a]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x40               64                     r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x40               64                     r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519a     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x64` and is now `0x555555558014`. `rip` was `0x555555555193` and is now `0x55555555519a`. The instruction is 7 bytes long (`48 8d 3d 7a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 131, line 93: `mov esi, ebx`

*load the size*

```text
(gdb) x/i $rip
=> 0x55555555519a <Show_Room.Show_Room_Show+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x40               64                     r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x40               64                     r12 0x555555558080     93824992247936         es     0x0                0
* rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519c     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is 100 (in hex `0x64`). Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0x64`. `rip` was `0x55555555519a` and is now `0x55555555519c`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 131, line 94: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555519c <Show_Room.Show_Room_Show+9>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x555555558040     93824992247872         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x40               64                     r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519e     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 64 (in hex `0x40`).
- **Registers:**  `rax` was `0x40` and is now `0x0`. `rip` was `0x55555555519c` and is now `0x55555555519e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 131, line 95: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555519e <Show_Room.Show_Room_Show+11>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                  * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a3     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rdx` was `0x40` and is now `0x0`. `rsi` was `0x64` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558014` and is now `0x7fffffffe7c0`. `r10` was `0x555555558040` and is now `0x1`. `rip` was `0x55555555519e` and is now `0x5555555551a3`. The instruction is 5 bytes long (`e8 8d fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 96 of 131, line 96: `mov rax, r12`

*load the address*

```text
(gdb) x/i $rip
=> 0x5555555551a3 <Show_Room.Show_Room_Show+16>:    mov    rax,r12
(gdb) stepi
(gdb) info registers
* rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a6     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 8 bytes from `r12` into `rax`. The number is `0x555555558080`. Before, `rax` held 20 (in hex `0x14`). That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x14` and is now `0x555555558080`. `rip` was `0x5555555551a3` and is now `0x5555555551a6`. The instruction is 3 bytes long (`4c 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 131, line 98: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <Show_Room.Show_Room_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551aa     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551d0    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551a6` and is now `0x5555555551aa`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 98 of 131, line 99: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551aa <Show_Room.Show_Room_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x64               100                    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ac     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551d0
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x555555558080` and is now `0x7fffffffeaf8`. `rip` was `0x5555555551aa` and is now `0x5555555551ac`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 99 of 131, line 100: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ac <Show_Room.Show_Room_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551ad     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551d0    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551ae    0x00007fffffffea30
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x64` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551ac` and is now `0x5555555551ad`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 100 of 131, line 101: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551ad <Show_Room.Show_Room_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d0     <main+34>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551d0`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551ad` and is now `0x5555555551d0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `d0 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 101 of 131, line 120: `mov edi, 200`

*load the size*

```text
(gdb) x/i $rip
=> 0x5555555551d0 <main+34>:    mov    edi,0xc8
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d5     <main+39>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It puts the number 200 (in hex `0xc8`) into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7c0` (with a sign that is -6208). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0xc8`. `rip` was `0x5555555551d0` and is now `0x5555555551d5`. The instruction is 5 bytes long (`bf c8 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 131, line 121: `call Show_Room`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x5555555551d5 <main+39>:    call   0x55555555516b <Show_Room.Show_Room_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555516b     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551da    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551ae    0x00007fffffffea30
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551da`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551d5` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `da 51 55 55 55 55 00 00`. As a number that is `0x5555555551da`.

#### Step 103 of 131, line 79: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555516b <Show_Room.Show_Room_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551da
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555516b` and is now `0x55555555516c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 104 of 131, line 80: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555516c <Show_Room.Show_Room_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555516e     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551da    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 105 of 131, line 81: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555516e <Show_Room.Show_Room_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555172     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551da
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x55555555516e` and is now `0x555555555172`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 106 of 131, line 82: `mov ebx, edi`

*keep the size*

```text
(gdb) x/i $rip
=> 0x555555555172 <Show_Room.Show_Room_Push_Registers+7>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
* rbx 0xc8               200                    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551da
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is 200 (in hex `0xc8`). Before, `ebx` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0xc8`. `rip` was `0x555555555172` and is now `0x555555555174`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 131, line 83: `call Give`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x555555555174 <Show_Room.Show_Room_Push_Registers+9>:    call   0x555555555140 <Give.Give_Round>
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Give.Give_Round>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551da    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555179`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Give`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555174` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `79 51 55 55 55 55 00 00`. As a number that is `0x555555555179`.

#### Step 108 of 131, line 55: `lea eax, [rdi+15]`

*expect a rest*

```text
(gdb) x/i $rip
=> 0x555555555140 <Give.Give_Round>:    lea    eax,[rdi+0xf]
(gdb) stepi
(gdb) info registers
* rax 0xd7               215                    r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555143     <Give.Give_Round+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551da    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rdi` holds 200 (in hex `0xc8`). The result 215 (in hex `0xd7`) goes into `eax`.
- **Registers:**  `rax` was `0x555555558080` and is now `0xd7`. `rip` was `0x555555555140` and is now `0x555555555143`. The instruction is 3 bytes long (`8d 47 0f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 131, line 56: `and eax, ~15`

*round up to a multiple of 16*

```text
(gdb) x/i $rip
=> 0x555555555143 <Give.Give_Round+3>:    and    eax,0xfffffff0
(gdb) stepi
(gdb) info registers
* rax 0xd0               208                    r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555146     <Give.Give_Round+6>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551da    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 1101 0111 first1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 1101 0000 result = 208`
- **Registers:**  `rax` was `0xd7` and is now `0xd0`. `rip` was `0x555555555143` and is now `0x555555555146`. The instruction is 3 bytes long (`83 e0 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 131, line 57: `mov r10d, [Used]`

*load how much is used*

```text
(gdb) x/i $rip
=> 0x555555555146 <Give.Give_Round+6>:    mov    r10d,DWORD PTR [rip+0x2ec3]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd0               208                    r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                  * r10 0xb0               176                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555514d     <Give.Give_Round+13>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551da    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/4xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Used`. It copies 4 bytes from the memory at `[Used]` into `r10d`. The number is 176 (in hex `0xb0`). Before, `r10d` held `1`. That old number is gone now. The memory at `[Used]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x1` and is now `0xb0`. `rip` was `0x555555555146` and is now `0x55555555514d`. The instruction is 7 bytes long (`44 8b 15 c3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Used`): `b0 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 176 (in hex `0xb0`).

#### Step 111 of 131, line 58: `add eax, r10d`

*add the new room*

```text
(gdb) x/i $rip
=> 0x55555555514d <Give.Give_Round+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x180              384                    r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0xb0               176                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555150     <Give.Give_Round+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551da    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `eax` held 208 (in hex `0xd0`). `r10d` holds 176 (in hex `0xb0`). The processor calculates 208 + 176 = 384 and puts the result into `eax`.
- **Registers:**  `rax` was `0xd0` and is now `0x180`. `rip` was `0x55555555514d` and is now `0x555555555150`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 131, line 59: `cmp eax, SIZE`

*does it fit?*

```text
(gdb) x/i $rip
=> 0x555555555150 <Give.Give_Round+16>:    cmp    eax,0x100
(gdb) stepi
(gdb) info registers
  rax 0x180              384                    r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0xb0               176                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555155     <Give.Give_Round+21>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551da    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `cmp` compares `eax`, which holds 384 (in hex `0x180`), with the number 256 (in hex `0x100`). Secretly it subtracts: 384 − 256 = 128. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555150` and is now `0x555555555155`. The instruction is 5 bytes long (`3d 00 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 131, line 60: `ja .Give_Full`

*no, the block is full*

```text
(gdb) x/i $rip
=> 0x555555555155 <Give.Give_Round+21>:    ja     0x555555555168 <Give.Give_Full>
(gdb) stepi
(gdb) info registers
  rax 0x180              384                    r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0xb0               176                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555168     <Give.Give_Full>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551da    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 0, `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Give_Full`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555155` and is now `0x555555555168`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 131, line 66: `xor eax, eax`

*there is no room*

```text
(gdb) x/i $rip
=> 0x555555555168 <Give.Give_Full>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0xb0               176                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555516a     <Give.Give_Full+2>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555179    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551da    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 384 (in hex `0x180`).
- **Registers:**  `rax` was `0x180` and is now `0x0`. `rip` was `0x555555555168` and is now `0x55555555516a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 131, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555516a <Give.Give_Full+2>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0xb0               176                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555179     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551da
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555179`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x55555555516a` and is now `0x555555555179`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `79 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 116 of 131, line 84: `mov r12, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_Room.Show_Room_Push_Registers+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0xb0               176                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517c     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551da
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0`. Before, `r12` held `0x7fffffffeaf8`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x0`. `rip` was `0x555555555179` and is now `0x55555555517c`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 131, line 85: `mov edx, -1`

*expect that there is none*

```text
(gdb) x/i $rip
=> 0x55555555517c <Show_Room.Show_Room_Push_Registers+17>:    mov    edx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0xb0               176                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0xffffffff         4294967295             r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555181     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551da
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It puts the number `0xffffffff` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xffffffff`. `rip` was `0x55555555517c` and is now `0x555555555181`. The instruction is 5 bytes long (`ba ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 131, line 86: `cmp r12, 0`

*is there one?*

```text
(gdb) x/i $rip
=> 0x555555555181 <Show_Room.Show_Room_Push_Registers+22>:    cmp    r12,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0xb0               176                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555185     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551da
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `cmp` compares `r12`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555181` and is now `0x555555555185`. The instruction is 4 bytes long (`49 83 fc 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 131, line 87: `je .Show_Room_Show`

*no, show it*

```text
(gdb) x/i $rip
=> 0x555555555185 <Show_Room.Show_Room_Push_Registers+26>:    je     0x555555555193 <Show_Room.Show_Room_Show>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0xb0               176                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0xc8               200                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555193     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551da
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Room_Show`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555185` and is now `0x555555555193`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 131, line 92: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555193 <Show_Room.Show_Room_Show>:    lea    rdi,[rip+0x2e7a]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0xb0               176                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519a     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551da
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0xc8` and is now `0x555555558014`. `rip` was `0x555555555193` and is now `0x55555555519a`. The instruction is 7 bytes long (`48 8d 3d 7a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 131, line 93: `mov esi, ebx`

*load the size*

```text
(gdb) x/i $rip
=> 0x55555555519a <Show_Room.Show_Room_Show+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0xb0               176                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x0                0                      es     0x0                0
* rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519c     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551da
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is 200 (in hex `0xc8`). Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0xc8`. `rip` was `0x55555555519a` and is now `0x55555555519c`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 131, line 94: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555519c <Show_Room.Show_Room_Show+9>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xc8               200                    r10 0xb0               176                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x0                0                      es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519e     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551da
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555519c` and is now `0x55555555519e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 131, line 95: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555519e <Show_Room.Show_Room_Show+11>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r9  0x1                1                      cs     0x33               51
  rbx 0xc8               200                  * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a3     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551da
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rdx` was `0xffffffff` and is now `0x0`. `rsi` was `0xc8` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558014` and is now `0x7fffffffe7c0`. `r9` was `0x0` and is now `0x1`. `r10` was `0xb0` and is now `0x1`. `rip` was `0x55555555519e` and is now `0x5555555551a3`. The instruction is 5 bytes long (`e8 8d fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 124 of 131, line 96: `mov rax, r12`

*load the address*

```text
(gdb) x/i $rip
=> 0x5555555551a3 <Show_Room.Show_Room_Show+16>:    mov    rax,r12
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0xc8               200                    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a6     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551da
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It copies 8 bytes from `r12` into `rax`. The number is `0`. Before, `rax` held 20 (in hex `0x14`). That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x5555555551a3` and is now `0x5555555551a6`. The instruction is 3 bytes long (`4c 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 131, line 98: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <Show_Room.Show_Room_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0xc8               200                    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551aa     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551da    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551a6` and is now `0x5555555551aa`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 126 of 131, line 99: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551aa <Show_Room.Show_Room_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0xc8               200                    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ac     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551da
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x0` and is now `0x7fffffffeaf8`. `rip` was `0x5555555551aa` and is now `0x5555555551ac`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 127 of 131, line 100: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ac <Show_Room.Show_Room_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551ad     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551da    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551ae    0x00007fffffffea30
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0xc8` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551ac` and is now `0x5555555551ad`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 128 of 131, line 101: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551ad <Show_Room.Show_Room_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551da     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551da`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551ad` and is now `0x5555555551da`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `da 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 129 of 131, line 123: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551da <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551dc     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x5555555551da` and is now `0x5555555551dc`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 131, line 124: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551dc <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x5555555551e0     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551ae    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe9c0`. The processor calculates 0x7fffffffe9c0 + 8 = 0x7fffffffe9c8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x5555555551dc` and is now `0x5555555551e0`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 131 of 131, line 125: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551e0 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551ae
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x6e3378686fa5e767
(gdb) x/25xb 0x555555558010
0x555555558010:    0xb0    0x00    0x00    0x00    0x25    0x33    0x64    0x20
0x555555558018:    0x62    0x79    0x74    0x65    0x73    0x3a    0x20    0x70
0x555555558020:    0x6c    0x61    0x63    0x65    0x20    0x25    0x64    0x0a
0x555555558028:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x5555555551e0` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `pieces.asm`: the source code

```nasm
;
; FILE: pieces.asm
;
; DESCRIPTION:
; A heap that can use its rooms again.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

SIZE                          equ 256                           ; bytes of the big block
SMALLEST                      equ 32                            ; smallest piece worth a cut

struc Piece                                                     ; header in front of every room
.size:
  resq      1                                                   ; bytes, together with the header
.free:
  resq      1                                                   ; 1 if nobody uses it
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "[%d%c] ", 0                                        ; one piece

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Block:
  resb      SIZE                                                ; the big block

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes one free piece out of the whole block.
;
; @details It must run before the first room is given.
;
; @param   None
; @retval  None
;
Start_Heap:
.Start_Heap_Write:
  lea       rax, [Block]                                        ; load address of the block
  mov       qword [rax+Piece.size], SIZE                        ; it has all bytes
  mov       qword [rax+Piece.free], 1                           ; nobody uses it
  ret                                                           ; return to caller

;
; @brief   Searches the first free piece that is large enough.
;
; @details A piece that is much too large is cut in two.
;
; @param   edi  how many bytes
; @retval  rax  address of the room, or 0 if there is none
;
Give:
.Give_Start:
  lea       r10d, [rdi+Piece_size+15]                           ; add the header and a rest
  and       r10d, ~15                                           ; round to a multiple of 16
  lea       rax, [Block]                                        ; begin with the first piece
  lea       r11, [Block+SIZE]                                   ; load address behind the block
.Give_Look:
  cmp       qword [rax+Piece.free], 0                           ; does somebody use it?
  je        .Give_Next                                          ; yes, go on
  cmp       [rax+Piece.size], r10                               ; is it large enough?
  jae       .Give_Found                                         ; yes, take it
.Give_Next:
  add       rax, [rax+Piece.size]                               ; go to the next piece
  cmp       rax, r11                                            ; is this the end?
  jb        .Give_Look                                          ; no, look at it
  xor       eax, eax                                            ; there is no room
  ret                                                           ; return to caller
.Give_Found:
  mov       r11, [rax+Piece.size]                               ; load its size
  sub       r11, r10                                            ; how much is left over?
  cmp       r11, SMALLEST                                       ; is it worth a cut?
  jb        .Give_Take                                          ; no, take all of it
  mov       [rax+Piece.size], r10                               ; the first part is the room
  mov       [rax+r10+Piece.size], r11                           ; the second part is a new piece
  mov       qword [rax+r10+Piece.free], 1                       ; nobody uses it
.Give_Take:
  mov       qword [rax+Piece.free], 0                           ; the piece is used now
  add       rax, Piece_size                                     ; the room begins behind the header
  ret                                                           ; return to caller

;
; @brief   Makes a piece free and glues free neighbors together.
;
; @details It walks through the block once.
;
; @param   rdi  address of the room
; @retval  None
;
Take_Back:
.Take_Back_Free:
  mov       qword [rdi-Piece_size+Piece.free], 1                ; nobody uses it any more
  lea       rax, [Block]                                        ; begin with the first piece
  lea       r11, [Block+SIZE]                                   ; load address behind the block
.Take_Back_Look:
  mov       r10, rax                                            ; copy the address
  add       r10, [rax+Piece.size]                               ; here begins the next piece
  cmp       r10, r11                                            ; is there none?
  jae       .Take_Back_Done                                     ; then stop
  cmp       qword [rax+Piece.free], 0                           ; is the first one used?
  je        .Take_Back_Next                                     ; yes, go on
  cmp       qword [r10+Piece.free], 0                           ; is the second one used?
  je        .Take_Back_Next                                     ; yes, go on
  mov       r10, [r10+Piece.size]                               ; load the size of the second one
  add       [rax+Piece.size], r10                               ; the first one takes it
  jmp       .Take_Back_Look                                     ; look at the same piece again
.Take_Back_Next:
  mov       rax, r10                                            ; go to the next piece
  jmp       .Take_Back_Look                                     ; look at it
.Take_Back_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the size of all pieces and who is free.
;
; @details It walks from header to header.
;
; @param   None
; @retval  None
;
Show_Pieces:
.Show_Pieces_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Block]                                        ; begin with the first piece
.Show_Pieces_Next:
  mov       rsi, [rbx+Piece.size]                               ; load the size
  mov       eax, '-'                                            ; expect a free piece
  mov       r10d, '#'                                           ; and this for a used one
  cmp       qword [rbx+Piece.free], 0                           ; is it used?
  cmove     eax, r10d                                           ; yes, take the other letter
  lea       rdi, [Form]                                         ; load address of the line
  mov       edx, eax                                            ; load the letter
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  add       rbx, [rbx+Piece.size]                               ; go to the next piece
  lea       rax, [Block+SIZE]                                   ; load address behind the block
  cmp       rbx, rax                                            ; compare both
  jb        .Show_Pieces_Next                                   ; repeat for all
  mov       edi, 10                                             ; load the letter
  call      putchar wrt ..plt                                   ; end the line
.Show_Pieces_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks for rooms and gives them back.
;
; @details # is used, - is free. The numbers are the sizes with the header.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  call      Start_Heap                                          ; begin with one free piece
  call      Show_Pieces                                         ; show it
  mov       edi, 40                                             ; load the size
  call      Give                                                ; ask for a room
  mov       rbx, rax                                            ; keep room 0
  call      Show_Pieces                                         ; show all pieces
  mov       edi, 20                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r12, rax                                            ; keep room 1
  call      Show_Pieces                                         ; show all pieces
  mov       edi, 60                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r13, rax                                            ; keep room 2
  call      Show_Pieces                                         ; show all pieces
  mov       rdi, rbx                                            ; load address of room 0
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
  mov       edi, 10                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r14, rax                                            ; keep room 3
  call      Show_Pieces                                         ; show all pieces
  mov       rdi, r12                                            ; load address of room 1
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
  mov       rdi, r13                                            ; load address of room 2
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  pop       r14                                                 ; pop r14 from the stack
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
| 15       | `extern putchar`                                          | `putchar` is not in this file. The linker finds it in a library. |
| 17       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 19       | `SIZE equ 256`                                            | It gives a number a name: `SIZE` means `256` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `SMALLEST equ 32`                                         | It gives a number a name: `SMALLEST` means `32` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `struc Piece`                                             | It begins the plan of a thing with several fields, called `Piece`. It makes no bytes. NASM only counts the distances of the fields. |
| 23       | `.size:`                                                  | A name for this place inside the data.                       |
| 24       | `resq 1`                                                  | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 25       | `.free:`                                                  | A name for this place inside the data.                       |
| 26       | `resq 1`                                                  | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 27       | `endstruc`                                                | The plan ends here. NASM now also knows `Piece_size`, the number of bytes of one whole thing. |
| 33       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 34       | `Form:`                                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 35       | `db "[%d%c] ", 0`                                         | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 41       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 42       | `alignb 16`                                               | It leaves bytes empty until the address is divisible by 16.  |
| 43       | `Block:`                                                  | A name for the memory that follows. In the code, `Block` is the address of its first byte, and `[Block]` is what lies there. |
| 44       | `resb SIZE`                                               | It reserves room in memory: `SIZE` times 1 byte. It is 0 when the program starts. |
| 50       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 60       | `Start_Heap:`                                             | The function `Start_Heap` begins here. What it does: Makes one free piece out of the whole block. |
| 61       | `.Start_Heap_Write:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Heap_Write`. |
| 62       | `lea rax, [Block]`                                        | It works out the address of `Block` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `mov qword [rax+Piece.size], SIZE`                        | It copies the number `SIZE` (that is 256) into the memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes). The old number there is gone. No flag changes. |
| 64       | `mov qword [rax+Piece.free], 1`                           | It copies the number 1 into the memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 65       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 75       | `Give:`                                                   | The function `Give` begins here. What it does: Searches the first free piece that is large enough. |
| 76       | `.Give_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Start`. |
| 77       | `lea r10d, [rdi+Piece_size+15]`                           | It works out the address in `rdi` plus the address of `Piece_size` plus 15 and puts this address into `r10d`. It only calculates: it does not read the memory. No flag changes. |
| 78       | `and r10d, ~15`                                           | It keeps the bits of `r10d` where the number `~15` also has a 1, and sets all others to 0. Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 79       | `lea rax, [Block]`                                        | It works out the address of `Block` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `lea r11, [Block+SIZE]`                                   | It works out the address of `Block` plus `SIZE` (that is 256) and puts this address into `r11`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `.Give_Look:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Look`. |
| 82       | `cmp qword [rax+Piece.free], 0`                           | It compares the number in memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 83       | `je .Give_Next`                                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Give_Next`. If no, it simply goes on with the next line. |
| 84       | `cmp [rax+Piece.size], r10`                               | It compares the number in memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes) with the number in `r10`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 85       | `jae .Give_Found`                                         | It asks: was the first number above or equal, without a sign? The flags know it: yes means CF is 0. If yes, the program goes on at `.Give_Found`. If no, it simply goes on with the next line. |
| 86       | `.Give_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Next`. |
| 87       | `add rax, [rax+Piece.size]`                               | It adds the number in memory at the address in `rax` plus the distance of the field `Piece.size` to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 88       | `cmp rax, r11`                                            | It compares the number in `rax` (8 bytes) with the number in `r11`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 89       | `jb .Give_Look`                                           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Give_Look`. If no, it simply goes on with the next line. |
| 90       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 91       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 92       | `.Give_Found:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Found`. |
| 93       | `mov r11, [rax+Piece.size]`                               | It goes to the memory at the address in `rax` plus the distance of the field `Piece.size`, reads 8 bytes and copies them into `r11`. The memory keeps its number. The old number in `r11` is gone. No flag changes. |
| 94       | `sub r11, r10`                                            | It subtracts the number in `r10` from `r11` (8 bytes). The difference stays in `r11`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 95       | `cmp r11, SMALLEST`                                       | It compares the number in `r11` (8 bytes) with the number `SMALLEST` (that is 32). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 96       | `jb .Give_Take`                                           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Give_Take`. If no, it simply goes on with the next line. |
| 97       | `mov [rax+Piece.size], r10`                               | It copies the number in `r10` into the memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes). The old number there is gone. No flag changes. |
| 98       | `mov [rax+r10+Piece.size], r11`                           | It copies the number in `r11` into the memory at the address in `rax` plus `r10` plus the distance of the field `Piece.size` (8 bytes). The old number there is gone. No flag changes. |
| 99       | `mov qword [rax+r10+Piece.free], 1`                       | It copies the number 1 into the memory at the address in `rax` plus `r10` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 100      | `.Give_Take:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Take`. |
| 101      | `mov qword [rax+Piece.free], 0`                           | It copies the number 0 into the memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 102      | `add rax, Piece_size`                                     | It adds the number `Piece_size` (the bytes of one whole `Piece`) to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 103      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 113      | `Take_Back:`                                              | The function `Take_Back` begins here. What it does: Makes a piece free and glues free neighbors together. |
| 114      | `.Take_Back_Free:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Free`. |
| 115      | `mov qword [rdi-Piece_size+Piece.free], 1`                | It copies the number 1 into the memory at the address in `rdi` minus the address of `Piece_size` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 116      | `lea rax, [Block]`                                        | It works out the address of `Block` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 117      | `lea r11, [Block+SIZE]`                                   | It works out the address of `Block` plus `SIZE` (that is 256) and puts this address into `r11`. It only calculates: it does not read the memory. No flag changes. |
| 118      | `.Take_Back_Look:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Look`. |
| 119      | `mov r10, rax`                                            | It copies the number in `rax` into `r10`. `rax` keeps its number, the old number in `r10` is gone. No flag changes. |
| 120      | `add r10, [rax+Piece.size]`                               | It adds the number in memory at the address in `rax` plus the distance of the field `Piece.size` to `r10` (8 bytes). The sum stays in `r10`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 121      | `cmp r10, r11`                                            | It compares the number in `r10` (8 bytes) with the number in `r11`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 122      | `jae .Take_Back_Done`                                     | It asks: was the first number above or equal, without a sign? The flags know it: yes means CF is 0. If yes, the program goes on at `.Take_Back_Done`. If no, it simply goes on with the next line. |
| 123      | `cmp qword [rax+Piece.free], 0`                           | It compares the number in memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 124      | `je .Take_Back_Next`                                      | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Take_Back_Next`. If no, it simply goes on with the next line. |
| 125      | `cmp qword [r10+Piece.free], 0`                           | It compares the number in memory at the address in `r10` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 126      | `je .Take_Back_Next`                                      | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Take_Back_Next`. If no, it simply goes on with the next line. |
| 127      | `mov r10, [r10+Piece.size]`                               | It goes to the memory at the address in `r10` plus the distance of the field `Piece.size`, reads 8 bytes and copies them into `r10`. The memory keeps its number. The old number in `r10` is gone. No flag changes. |
| 128      | `add [rax+Piece.size], r10`                               | It adds the number in `r10` to the memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 129      | `jmp .Take_Back_Look`                                     | It jumps to `.Take_Back_Look`, always, without a question. The program goes on there. No flag changes. |
| 130      | `.Take_Back_Next:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Next`. |
| 131      | `mov rax, r10`                                            | It copies the number in `r10` into `rax`. `r10` keeps its number, the old number in `rax` is gone. No flag changes. |
| 132      | `jmp .Take_Back_Look`                                     | It jumps to `.Take_Back_Look`, always, without a question. The program goes on there. No flag changes. |
| 133      | `.Take_Back_Done:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Done`. |
| 134      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 144      | `Show_Pieces:`                                            | The function `Show_Pieces` begins here. What it does: Shows the size of all pieces and who is free. |
| 145      | `.Show_Pieces_Push_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pieces_Push_Registers`. |
| 146      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 147      | `lea rbx, [Block]`                                        | It works out the address of `Block` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 148      | `.Show_Pieces_Next:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pieces_Next`. |
| 149      | `mov rsi, [rbx+Piece.size]`                               | It goes to the memory at the address in `rbx` plus the distance of the field `Piece.size`, reads 8 bytes and copies them into `rsi`. The memory keeps its number. The old number in `rsi` is gone. No flag changes. |
| 150      | `mov eax, '-'`                                            | It puts the letter - (code 45) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 151      | `mov r10d, '#'`                                           | It puts the letter \# (code 35) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 152      | `cmp qword [rbx+Piece.free], 0`                           | It compares the number in memory at the address in `rbx` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 153      | `cmove eax, r10d`                                         | It copies the number in `r10d` into `eax`, but only if both numbers were equal (ZF is 1). If not, `eax` keeps its number. There is no jump. No flag changes. |
| 154      | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 155      | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 156      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 157      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 158      | `add rbx, [rbx+Piece.size]`                               | It adds the number in memory at the address in `rbx` plus the distance of the field `Piece.size` to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 159      | `lea rax, [Block+SIZE]`                                   | It works out the address of `Block` plus `SIZE` (that is 256) and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 160      | `cmp rbx, rax`                                            | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 161      | `jb .Show_Pieces_Next`                                    | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Show_Pieces_Next`. If no, it simply goes on with the next line. |
| 162      | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 163      | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 164      | `.Show_Pieces_Pop_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pieces_Pop_Registers`. |
| 165      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 166      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 176      | `main:`                                                   | The function `main` begins here. What it does: Asks for rooms and gives them back. |
| 177      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 178      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 179      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 180      | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 181      | `push r14`                                                | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 182      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 183      | `call Start_Heap`                                         | It calls the function `Start_Heap`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Heap`. When `Start_Heap` is done, its `ret` comes back to the next line. What `Start_Heap` does: Makes one free piece out of the whole block. |
| 184      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 185      | `mov edi, 40`                                             | It puts the number 40 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 186      | `call Give`                                               | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 187      | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 188      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 189      | `mov edi, 20`                                             | It puts the number 20 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 190      | `call Give`                                               | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 191      | `mov r12, rax`                                            | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 192      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 193      | `mov edi, 60`                                             | It puts the number 60 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 194      | `call Give`                                               | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 195      | `mov r13, rax`                                            | It copies the number in `rax` into `r13`. `rax` keeps its number, the old number in `r13` is gone. No flag changes. |
| 196      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 197      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 198      | `call Take_Back`                                          | It calls the function `Take_Back`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Back`. When `Take_Back` is done, its `ret` comes back to the next line. What `Take_Back` does: Makes a piece free and glues free neighbors together. |
| 199      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 200      | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 201      | `call Give`                                               | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 202      | `mov r14, rax`                                            | It copies the number in `rax` into `r14`. `rax` keeps its number, the old number in `r14` is gone. No flag changes. |
| 203      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 204      | `mov rdi, r12`                                            | It copies the number in `r12` into `rdi`. `r12` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 205      | `call Take_Back`                                          | It calls the function `Take_Back`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Back`. When `Take_Back` is done, its `ret` comes back to the next line. What `Take_Back` does: Makes a piece free and glues free neighbors together. |
| 206      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 207      | `mov rdi, r13`                                            | It copies the number in `r13` into `rdi`. `r13` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 208      | `call Take_Back`                                          | It calls the function `Take_Back`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Back`. When `Take_Back` is done, its `ret` comes back to the next line. What `Take_Back` does: Makes a piece free and glues free neighbors together. |
| 209      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 210      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 211      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 212      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 213      | `pop r14`                                                 | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 214      | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 215      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 216      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 217      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 223      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `pieces` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK052
$ nasm -f elf64 pieces.asm
$ gcc pieces.o -o pieces
$ gdb -q ./pieces
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555244 in main ()
(gdb) x/i $rip
=> 0x555555555244 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 52 pieces
```

#### Step 1 of 623, line 178: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555244 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe8a8     140737488349352        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe770     0x7fffffffe770       * rip    0x555555555245     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe780:    0x00007fffffffe860    0x00007fffffffe8a8
0x7fffffffe790:    0x00000001f7fc0000    0x0000555555555244
0x7fffffffe7a0:    0x00007fffffffe7e0    0x00007ffff7fe2d46
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe778` becomes `0x7fffffffe770`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe778` and is now `0x7fffffffe770`. `rip` was `0x555555555244` and is now `0x555555555245`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe770`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 623, line 179: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555245 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe8a8     140737488349352        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe768     0x7fffffffe768       * rip    0x555555555247     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
0x7fffffffe788:    0x00007fffffffe8a8    0x00000001f7fc0000
0x7fffffffe798:    0x0000555555555244    0x00007fffffffe7e0
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe770` becomes `0x7fffffffe768`. Then the number `0x7fffffffe8a8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe770` and is now `0x7fffffffe768`. `rip` was `0x555555555245` and is now `0x555555555247`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe768`, holds `a8 e8 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe8a8`.

#### Step 3 of 623, line 180: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555247 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe8a8     140737488349352        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555555249     <main+5>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe780:    0x00007fffffffe860    0x00007fffffffe8a8
0x7fffffffe790:    0x00000001f7fc0000    0x0000555555555244
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe768` becomes `0x7fffffffe760`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe768` and is now `0x7fffffffe760`. `rip` was `0x555555555247` and is now `0x555555555249`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe760`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 623, line 181: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555249 <main+5>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe8a8     140737488349352        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe758     0x7fffffffe758       * rip    0x55555555524b     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
0x7fffffffe788:    0x00007fffffffe8a8    0x00000001f7fc0000
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe760` becomes `0x7fffffffe758`. Then the number `0x7ffff7ffd000` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe760` and is now `0x7fffffffe758`. `rip` was `0x555555555249` and is now `0x55555555524b`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe758`, holds `00 d0 ff f7 ff 7f 00 00`. As a number that is `0x7ffff7ffd000`.

#### Step 5 of 623, line 182: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555524b <main+7>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe8a8     140737488349352        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe750     0x7fffffffe750       * rip    0x55555555524f     <main+11>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe780:    0x00007fffffffe860    0x00007fffffffe8a8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `rsp` held `0x7fffffffe758`. The processor calculates 0x7fffffffe758 − 8 = 0x7fffffffe750 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe758` and is now `0x7fffffffe750`. `rip` was `0x55555555524b` and is now `0x55555555524f`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 6 of 623, line 183: `call Start_Heap`

*begin with one free piece*

```text
(gdb) x/i $rip
=> 0x55555555524f <main+11>:    call   0x555555555150 <Start_Heap.Start_Heap_Write>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe8a8     140737488349352        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555150     <Start_Heap.Start_H…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555254    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555254`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Heap`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe750` and is now `0x7fffffffe748`. `rip` was `0x55555555524f` and is now `0x555555555150`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe748`, holds `54 52 55 55 55 55 00 00`. As a number that is `0x555555555254`.

#### Step 7 of 623, line 62: `lea rax, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x555555555150 <Start_Heap.Start_Heap_Write>:    lea    rax,[rip+0x2ed9]        # 0x555555558030
(gdb) stepi
(gdb) info registers
* rax 0x555555558030     93824992247856         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe8a8     140737488349352        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555157     <Start_Heap.Start_H…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555254    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rax`. This is the address of `Form+32`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555558030`. `rip` was `0x555555555150` and is now `0x555555555157`. The instruction is 7 bytes long (`48 8d 05 d9 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 623, line 63: `mov qword [rax+Piece.size], SIZE`

*it has all bytes*

```text
(gdb) x/i $rip
=> 0x555555555157 <Start_Heap.Start_Heap_Write+7>:    mov    QWORD PTR [rax],0x100
(gdb) x/8xb 0x555555558030
0x555555558030:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe8a8     140737488349352        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x55555555515e     <Start_Heap.Start_H…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555254    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558030
0x555555558030:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558030`. That is the address: `0x555555558030`. That is the place that we call `Form+32`. It puts the number 256 (in hex `0x100`) into the memory at `[rax+Piece.size]`. That fills 8 bytes. Before, the memory at `[rax+Piece.size]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515e`. The instruction is 7 bytes long (`48 c7 00 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558030` (`Form+32`) were `00 00 00 00 00 00 00 00` and are now `00 01 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 256 (in hex `0x100`).

#### Step 9 of 623, line 64: `mov qword [rax+Piece.free], 1`

*nobody uses it*

```text
(gdb) x/i $rip
=> 0x55555555515e <Start_Heap.Start_Heap_Write+14>:    mov    QWORD PTR [rax+0x8],0x1
(gdb) x/8xb 0x555555558038
0x555555558038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe8a8     140737488349352        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555166     <Start_Heap.Start_H…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555254    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558038
0x555555558038:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558030`. It calculates `rax+0x8` and gets `0x555555558038`. That is the place that we call `Form+40`. It puts the number `1` into the memory at `[rax+Piece.free]`. That fills 8 bytes. Before, the memory at `[rax+Piece.free]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x55555555515e` and is now `0x555555555166`. The instruction is 8 bytes long (`48 c7 40 08 01 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558038` (`Form+40`) were `00 00 00 00 00 00 00 00` and are now `01 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 10 of 623, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555166 <Start_Heap.Start_Heap_Write+22>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe8a8     140737488349352        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe750     0x7fffffffe750       * rip    0x555555555254     <main+16>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe780:    0x00007fffffffe860    0x00007fffffffe8a8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555254`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe748` and is now `0x7fffffffe750`. `rip` was `0x555555555166` and is now `0x555555555254`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe748`. There stood `54 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 11 of 623, line 184: `call Show_Pieces`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555254 <main+16>:    call   0x5555555551fa <Show_Pieces.Show_Pieces_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe8a8     140737488349352        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551fa     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555259    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555259`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Pieces`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe750` and is now `0x7fffffffe748`. `rip` was `0x555555555254` and is now `0x5555555551fa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe748`, holds `59 52 55 55 55 55 00 00`. As a number that is `0x555555555259`.

#### Step 12 of 623, line 146: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551fa <Show_Pieces.Show_Pieces_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe8a8     140737488349352        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x5555555551fb     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe748` becomes `0x7fffffffe740`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe748` and is now `0x7fffffffe740`. `rip` was `0x5555555551fa` and is now `0x5555555551fb`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe740`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 13 of 623, line 147: `lea rbx, [Block]`

*begin with the first piece*

```text
(gdb) x/i $rip
=> 0x5555555551fb <Show_Pieces.Show_Pieces_Push_Registers+1>:    lea    rbx,[rip+0x2e2e]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe8a8     140737488349352        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555202     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rbx`. This is the address of `Form+32`.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558030`. `rip` was `0x5555555551fb` and is now `0x555555555202`. The instruction is 7 bytes long (`48 8d 1d 2e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 623, line 149: `mov rsi, [rbx+Piece.size]`

*load the size*

```text
(gdb) x/i $rip
=> 0x555555555202 <Show_Pieces.Show_Pieces_Next>:    mov    rsi,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558030
0x555555558030:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
* rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555205     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558030
0x555555558030:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. That is the address: `0x555555558030`. That is the place that we call `Form+32`. It copies 8 bytes from the memory at `[rbx+Piece.size]` into `rsi`. The number is 256 (in hex `0x100`). Before, `rsi` held `0x7fffffffe8a8`. That old number is gone now. The memory at `[rbx+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffe8a8` and is now `0x100`. `rip` was `0x555555555202` and is now `0x555555555205`. The instruction is 3 bytes long (`48 8b 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558030` (`Form+32`): `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

#### Step 15 of 623, line 150: `mov eax, '-'`

*expect a free piece*

```text
(gdb) x/i $rip
=> 0x555555555205 <Show_Pieces.Show_Pieces_Next+3>:    mov    eax,0x2d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x55555555520a     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 45 (in hex `0x2d`) into `eax`. That fills 4 bytes. Before, `eax` held `0x55558030`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558030` and is now `0x2d`. `rip` was `0x555555555205` and is now `0x55555555520a`. The instruction is 5 bytes long (`b8 2d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 623, line 151: `mov r10d, '#'`

*and this for a used one*

```text
(gdb) x/i $rip
=> 0x55555555520a <Show_Pieces.Show_Pieces_Next+8>:    mov    r10d,0x23
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856       * r10 0x23               35                     ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555210     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 35 (in hex `0x23`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0x23`. `rip` was `0x55555555520a` and is now `0x555555555210`. The instruction is 6 bytes long (`41 ba 23 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 623, line 152: `cmp qword [rbx+Piece.free], 0`

*is it used?*

```text
(gdb) x/i $rip
=> 0x555555555210 <Show_Pieces.Show_Pieces_Next+14>:    cmp    QWORD PTR [rbx+0x8],0x0
(gdb) x/8xb 0x555555558038
0x555555558038:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555215     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558038
0x555555558038:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. It calculates `rbx+0x8` and gets `0x555555558038`. That is the place that we call `Form+40`. `cmp` compares the memory at `[rbx+Piece.free]`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555210` and is now `0x555555555215`. The instruction is 5 bytes long (`48 83 7b 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558038` (`Form+40`): `01 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 18 of 623, line 153: `cmove eax, r10d`

*yes, take the other letter*

```text
(gdb) x/i $rip
=> 0x555555555215 <Show_Pieces.Show_Pieces_Next+19>:    cmove  eax,r10d
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555219     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so it copies nothing and `eax` keeps 45 (in hex `0x2d`).
- **Registers:**  `rip` was `0x555555555215` and is now `0x555555555219`. The instruction is 4 bytes long (`41 0f 44 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 623, line 154: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555219 <Show_Pieces.Show_Pieces_Next+23>:    lea    rdi,[rip+0x2df0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe8b8     140737488349368        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555220     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555219` and is now `0x555555555220`. The instruction is 7 bytes long (`48 8d 3d f0 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 623, line 155: `mov edx, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555220 <Show_Pieces.Show_Pieces_Next+30>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
* rdx 0x2d               45                     r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555222     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 45 (in hex `0x2d`). Before, `edx` held `0xffffe8b8` (with a sign that is -5960). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffe8b8` and is now `0x2d`. `rip` was `0x555555555220` and is now `0x555555555222`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 623, line 156: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555222 <Show_Pieces.Show_Pieces_Next+32>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x2d               45                     r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555224     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 45 (in hex `0x2d`).
- **Registers:**  `rax` was `0x2d` and is now `0x0`. `rip` was `0x555555555222` and is now `0x555555555224`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 623, line 157: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555224 <Show_Pieces.Show_Pieces_Next+34>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                    * r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
* rsi 0x7fffffffe590     140737488348560        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555229     <Show_Pieces.Show_P…   gs_base 0x0                0
* r8  0x7                7                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7`. `rcx` was `0x555555557db8` and is now `0x0`. `rdx` was `0x2d` and is now `0x0`. `rsi` was `0x100` and is now `0x7fffffffe590`. `rdi` was `0x555555558010` and is now `0x7fffffffe560`. `r8` was `0x7ffff7e12680` and is now `0x7`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x23` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555224` and is now `0x555555555229`. The instruction is 5 bytes long (`e8 17 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 623, line 158: `add rbx, [rbx+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x555555555229 <Show_Pieces.Show_Pieces_Next+39>:    add    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558030
0x555555558030:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555558130     93824992248112         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe590     140737488348560        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x55555555522c     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558030
0x555555558030:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. That is the address: `0x555555558030`. That is the place that we call `Form+32`. `rbx` held `0x555555558030`. The memory at `[rbx+Piece.size]` holds 256 (in hex `0x100`). The processor calculates 0x555555558030 + 256 = 0x555555558130 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558030` and is now `0x555555558130`. `rip` was `0x555555555229` and is now `0x55555555522c`. The instruction is 3 bytes long (`48 03 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558030` (`Form+32`): `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

#### Step 24 of 623, line 159: `lea rax, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x55555555522c <Show_Pieces.Show_Pieces_Next+42>:    lea    rax,[rip+0x2efd]        # 0x555555558130
(gdb) stepi
(gdb) info registers
* rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe590     140737488348560        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555233     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558130` goes into `rax`. This is the address of `Form+288`.
- **Registers:**  `rax` was `0x7` and is now `0x555555558130`. `rip` was `0x55555555522c` and is now `0x555555555233`. The instruction is 7 bytes long (`48 8d 05 fd 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 623, line 160: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555555233 <Show_Pieces.Show_Pieces_Next+49>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe590     140737488348560        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555236     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555558130`, with `rax`, which holds `0x555555558130`. Secretly it subtracts: 0x555555558130 − 0x555555558130 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555233` and is now `0x555555555236`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 25 of the 623 steps of `pieces`.** You find all of them in the extra book [39-allocator.pdf](../textbook/steps/39-allocator.pdf).

The other steps follow in [Week 53a](../WEEK053/WEEK053a.md).

---

## More Programs

The extra book [39-allocator.pdf](../textbook/steps/39-allocator.pdf) shows the steps of the other programs of this chapter, too: `arena` (210), `bestfit` (570), `broken` (16), `fixed` (16), `order` (11), `total` (128).

[Back to Week 52](WEEK052.md)
