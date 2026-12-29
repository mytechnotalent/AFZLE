# Week 48a: Every Line and Every Step in GDB

This is the second notebook of [Week 48](WEEK048.md), *Text: ASCII, UTF-8, UTF-16 and Numbers as Letters*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `to_text.asm`: the source code

```nasm
;
; FILE: to_text.asm
;
; DESCRIPTION:
; Turns a number into text, without printf.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern puts                                                     ; writes one line of text

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Number:
  dd        45210                                               ; number to show

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Digits:
  resb      16                                                  ; room for the digits
Digits_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes a number as decimal digits.
;
; @details The digits come out in the wrong order, so it writes from the end.
;
; @param   edi  the number
; @param   rsi  address behind the last place
; @retval  rax  address of the first digit
;
To_Text:
.To_Text_Start:
  mov       eax, edi                                            ; load the number
  mov       r10, rsi                                            ; begin behind the last place
  mov       r11d, 10                                            ; load the divisor
  dec       r10                                                 ; go one place back
  mov       byte [r10], 0                                       ; the text ends here
.To_Text_Next:
  xor       edx, edx                                            ; clear the upper half
  div       r11d                                                ; take the last digit off
  add       edx, '0'                                            ; make it a letter
  dec       r10                                                 ; go one place back
  mov       [r10], dl                                           ; store the letter
  cmp       eax, 0                                              ; is anything left?
  jne       .To_Text_Next                                       ; yes, go on
  mov       rax, r10                                            ; the text begins here
  ret                                                           ; return to caller

;
; @brief   Shows a number as text.
;
; @details puts knows nothing about numbers.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, [Number]                                       ; load the number
  lea       rsi, [Digits_End]                                   ; load address behind the room
  call      To_Text                                             ; make a text
  mov       rdi, rax                                            ; load address of the text
  call      puts wrt ..plt                                      ; show it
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
| 14       | `extern puts`                                             | `puts` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Number:`                                                 | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 24       | `dd 45210`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 30       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 31       | `Digits:`                                                 | A name for the memory that follows. In the code, `Digits` is the address of its first byte, and `[Digits]` is what lies there. |
| 32       | `resb 16`                                                 | It reserves room in memory: `16` times 1 byte. It is 0 when the program starts. |
| 33       | `Digits_End:`                                             | A name for the memory that follows. In the code, `Digits_End` is the address of its first byte, and `[Digits_End]` is what lies there. |
| 39       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 50       | `To_Text:`                                                | The function `To_Text` begins here. What it does: Writes a number as decimal digits. |
| 51       | `.To_Text_Start:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Text_Start`. |
| 52       | `mov eax, edi`                                            | It copies the number in `edi` into `eax`. `edi` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 53       | `mov r10, rsi`                                            | It copies the number in `rsi` into `r10`. `rsi` keeps its number, the old number in `r10` is gone. No flag changes. |
| 54       | `mov r11d, 10`                                            | It puts the number 10 into `r11d`. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 55       | `dec r10`                                                 | It subtracts 1 from `r10` (8 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 56       | `mov byte [r10], 0`                                       | It copies the number 0 into the memory at the address in `r10` (1 byte). The old number there is gone. No flag changes. |
| 57       | `.To_Text_Next:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Text_Next`. |
| 58       | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 59       | `div r11d`                                                | It divides the number in `edx` and `eax` together by the number in `r11d`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 60       | `add edx, '0'`                                            | It adds the letter 0 (code 48) to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 61       | `dec r10`                                                 | It subtracts 1 from `r10` (8 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 62       | `mov [r10], dl`                                           | It copies the number in `dl` into the memory at the address in `r10` (1 byte). The old number there is gone. No flag changes. |
| 63       | `cmp eax, 0`                                              | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 64       | `jne .To_Text_Next`                                       | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.To_Text_Next`. If no, it simply goes on with the next line. |
| 65       | `mov rax, r10`                                            | It copies the number in `r10` into `rax`. `r10` keeps its number, the old number in `rax` is gone. No flag changes. |
| 66       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 76       | `main:`                                                   | The function `main` begins here. What it does: Shows a number as text. |
| 77       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 78       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 79       | `mov edi, [Number]`                                       | It goes to the memory at the place that is called `Number`, reads 4 bytes and copies them into `edi`. The memory keeps its number. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 80       | `lea rsi, [Digits_End]`                                   | It works out the address of `Digits_End` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `call To_Text`                                            | It calls the function `To_Text`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `To_Text`. When `To_Text` is done, its `ret` comes back to the next line. What `To_Text` does: Writes a number as decimal digits. |
| 82       | `mov rdi, rax`                                            | It copies the number in `rax` into `rdi`. `rax` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 83       | `call puts wrt ..plt`                                     | It calls the function `puts`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `puts`. When `puts` is done, its `ret` comes back to the next line. What `puts` does: writes one line of text. The words `wrt ..plt` let the linker find it in a library. |
| 84       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 85       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 86       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 87       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 93       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `to_text` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK048
$ nasm -f elf64 to_text.asm
$ gcc to_text.o -o to_text
$ gdb -q ./to_text
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555169 in main ()
(gdb) x/i $rip
=> 0x555555555169 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 48 to_text
```

#### Step 1 of 51, line 78: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555169 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516d     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555169
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555169` and is now `0x55555555516d`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 51, line 79: `mov edi, [Number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555516d <main+4>:    mov    edi,DWORD PTR [rip+0x2e9d]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main+10>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555169
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Number`. It copies 4 bytes from the memory at `[Number]` into `edi`. The number is 45210 (in hex `0xb09a`). Before, `edi` held `1`. That old number is gone now. The memory at `[Number]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0xb09a`. `rip` was `0x55555555516d` and is now `0x555555555173`. The instruction is 6 bytes long (`8b 3d 9d 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Number`): `9a b0 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 45210 (in hex `0xb09a`).

#### Step 3 of 51, line 80: `lea rsi, [Digits_End]`

*load address behind the room*

```text
(gdb) x/i $rip
=> 0x555555555173 <main+10>:    lea    rsi,[rip+0x2eae]        # 0x555555558028
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517a     <main+17>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555169
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558028` goes into `rsi`. This is the address of `Number+24`.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x555555558028`. `rip` was `0x555555555173` and is now `0x55555555517a`. The instruction is 7 bytes long (`48 8d 35 ae 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 51, line 81: `call To_Text`

*make a text*

```text
(gdb) x/i $rip
=> 0x55555555517a <main+17>:    call   0x555555555140 <To_Text.To_Text_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <To_Text.To_Text_St…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555517f`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `To_Text`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555517a` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `7f 51 55 55 55 55 00 00`. As a number that is `0x55555555517f`.

#### Step 5 of 51, line 52: `mov eax, edi`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555140 <To_Text.To_Text_Start>:    mov    eax,edi
(gdb) stepi
(gdb) info registers
* rax 0xb09a             45210                  r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555142     <To_Text.To_Text_St…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** It copies 4 bytes from `edi` into `eax`. The number is 45210 (in hex `0xb09a`). Before, `eax` held `0xf7e19de8`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0xb09a`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`89 f8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 51, line 53: `mov r10, rsi`

*begin behind the last place*

```text
(gdb) x/i $rip
=> 0x555555555142 <To_Text.To_Text_Start+2>:    mov    r10,rsi
(gdb) stepi
(gdb) info registers
  rax 0xb09a             45210                  r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x555555558028     93824992247848         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555145     <To_Text.To_Text_St…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** It copies 8 bytes from `rsi` into `r10`. The number is `0x555555558028`. Before, `r10` held `0`. That old number is gone now. `rsi` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x0` and is now `0x555555558028`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`49 89 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 51, line 54: `mov r11d, 10`

*load the divisor*

```text
(gdb) x/i $rip
=> 0x555555555145 <To_Text.To_Text_Start+5>:    mov    r11d,0xa
(gdb) stepi
(gdb) info registers
  rax 0xb09a             45210                  r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558028     93824992247848         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232       * r11 0xa                10                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514b     <To_Text.To_Text_St…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `r11d`. That fills 4 bytes. Before, `r11d` held 515 (in hex `0x203`). That old number is gone now. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x203` and is now `0xa`. `rip` was `0x555555555145` and is now `0x55555555514b`. The instruction is 6 bytes long (`41 bb 0a 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 51, line 55: `dec r10`

*go one place back*

```text
(gdb) x/i $rip
=> 0x55555555514b <To_Text.To_Text_Start+11>:    dec    r10
(gdb) stepi
(gdb) info registers
  rax 0xb09a             45210                  r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x555555558027     93824992247847         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514e     <To_Text.To_Text_St…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `r10` held `0x555555558028`. `dec` subtracts 1, and now it holds `0x555555558027`.
- **Registers:**  `r10` was `0x555555558028` and is now `0x555555558027`. `rip` was `0x55555555514b` and is now `0x55555555514e`. The instruction is 3 bytes long (`49 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 51, line 56: `mov byte [r10], 0`

*the text ends here*

```text
(gdb) x/i $rip
=> 0x55555555514e <To_Text.To_Text_Start+14>:    mov    BYTE PTR [r10],0x0
(gdb) x/1xb 0x555555558027
0x555555558027:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb09a             45210                  r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558027     93824992247847         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/1xb 0x555555558027
0x555555558027:    0x00
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555558027`. That is the address: `0x555555558027`. That is the place that we call `Number+23`. It puts the number `0` into the memory at `[r10]`. That fills 1 byte. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555152`. The instruction is 4 bytes long (`41 c6 02 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555558027` (`Number+23`): `00`. The same bytes stood there before, so nothing looks different.

#### Step 10 of 51, line 58: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x555555555152 <To_Text.To_Text_Next>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0xb09a             45210                  r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558027     93824992247847         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555154     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0xffffeaf8` (with a sign that is -5384).
- **Registers:**  `rdx` was `0x7fffffffeaf8` and is now `0x0`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 51, line 59: `div r11d`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x555555555154 <To_Text.To_Text_Next+2>:    div    r11d
(gdb) stepi
(gdb) info registers
* rax 0x11a9             4521                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558027     93824992247847         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555157     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 45210. It is divided by `r11d`, which is 10. Division gives two results: 45210 : 10 = 4521, remainder 0. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0xb09a` and is now `0x11a9`. `rip` was `0x555555555154` and is now `0x555555555157`. The instruction is 3 bytes long (`41 f7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 51, line 60: `add edx, '0'`

*make it a letter*

```text
(gdb) x/i $rip
=> 0x555555555157 <To_Text.To_Text_Next+5>:    add    edx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x11a9             4521                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558027     93824992247847         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
* rdx 0x30               48                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `edx` held `0`. The processor calculates 0 + 48 = 48 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x30`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`83 c2 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 51, line 61: `dec r10`

*go one place back*

```text
(gdb) x/i $rip
=> 0x55555555515a <To_Text.To_Text_Next+8>:    dec    r10
(gdb) stepi
(gdb) info registers
  rax 0x11a9             4521                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x555555558026     93824992247846         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x30               48                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515d     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `r10` held `0x555555558027`. `dec` subtracts 1, and now it holds `0x555555558026`.
- **Registers:**  `r10` was `0x555555558027` and is now `0x555555558026`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`49 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 51, line 62: `mov [r10], dl`

*store the letter*

```text
(gdb) x/i $rip
=> 0x55555555515d <To_Text.To_Text_Next+11>:    mov    BYTE PTR [r10],dl
(gdb) x/1xb 0x555555558026
0x555555558026:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x11a9             4521                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558026     93824992247846         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x30               48                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555160     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/1xb 0x555555558026
0x555555558026:    0x30
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555558026`. That is the address: `0x555555558026`. That is the place that we call `Number+22`. It copies 1 byte from `dl` into the memory at `[r10]`. The number is 48 (in hex `0x30`). Before, the memory at `[r10]` held `0`. That old number is gone now. `dl` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555515d` and is now `0x555555555160`. The instruction is 3 bytes long (`41 88 12`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558026` (`Number+22`) were `00` and are now `30`. The lowest byte stands first.

#### Step 15 of 51, line 63: `cmp eax, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x555555555160 <To_Text.To_Text_Next+14>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x11a9             4521                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558026     93824992247846         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x30               48                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555163     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `cmp` compares `eax`, which holds 4521 (in hex `0x11a9`), with the number `0`. Secretly it subtracts: 4521 − 0 = 4521. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 51, line 64: `jne .To_Text_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x555555555163 <To_Text.To_Text_Next+17>:    jne    0x555555555152 <To_Text.To_Text_Next>
(gdb) stepi
(gdb) info registers
  rax 0x11a9             4521                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558026     93824992247846         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x30               48                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.To_Text_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555163` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 51, line 58: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x555555555152 <To_Text.To_Text_Next>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x11a9             4521                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558026     93824992247846         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555154     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 48 (in hex `0x30`).
- **Registers:**  `rdx` was `0x30` and is now `0x0`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 51, line 59: `div r11d`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x555555555154 <To_Text.To_Text_Next+2>:    div    r11d
(gdb) stepi
(gdb) info registers
* rax 0x1c4              452                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558026     93824992247846         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555157     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 4521. It is divided by `r11d`, which is 10. Division gives two results: 4521 : 10 = 452, remainder 1. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x11a9` and is now `0x1c4`. `rdx` was `0x0` and is now `0x1`. `rip` was `0x555555555154` and is now `0x555555555157`. The instruction is 3 bytes long (`41 f7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 51, line 60: `add edx, '0'`

*make it a letter*

```text
(gdb) x/i $rip
=> 0x555555555157 <To_Text.To_Text_Next+5>:    add    edx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x1c4              452                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558026     93824992247846         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
* rdx 0x31               49                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `edx` held `1`. The processor calculates 1 + 48 = 49 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x1` and is now `0x31`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`83 c2 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 51, line 61: `dec r10`

*go one place back*

```text
(gdb) x/i $rip
=> 0x55555555515a <To_Text.To_Text_Next+8>:    dec    r10
(gdb) stepi
(gdb) info registers
  rax 0x1c4              452                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x555555558025     93824992247845         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x31               49                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515d     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `r10` held `0x555555558026`. `dec` subtracts 1, and now it holds `0x555555558025`.
- **Registers:**  `r10` was `0x555555558026` and is now `0x555555558025`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`49 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 51, line 62: `mov [r10], dl`

*store the letter*

```text
(gdb) x/i $rip
=> 0x55555555515d <To_Text.To_Text_Next+11>:    mov    BYTE PTR [r10],dl
(gdb) x/1xb 0x555555558025
0x555555558025:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1c4              452                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558025     93824992247845         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x31               49                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555160     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/1xb 0x555555558025
0x555555558025:    0x31
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555558025`. That is the address: `0x555555558025`. That is the place that we call `Number+21`. It copies 1 byte from `dl` into the memory at `[r10]`. The number is 49 (in hex `0x31`). Before, the memory at `[r10]` held `0`. That old number is gone now. `dl` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555515d` and is now `0x555555555160`. The instruction is 3 bytes long (`41 88 12`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558025` (`Number+21`) were `00` and are now `31`. The lowest byte stands first.

#### Step 22 of 51, line 63: `cmp eax, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x555555555160 <To_Text.To_Text_Next+14>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1c4              452                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558025     93824992247845         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x31               49                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555163     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `cmp` compares `eax`, which holds 452 (in hex `0x1c4`), with the number `0`. Secretly it subtracts: 452 − 0 = 452. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 51, line 64: `jne .To_Text_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x555555555163 <To_Text.To_Text_Next+17>:    jne    0x555555555152 <To_Text.To_Text_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1c4              452                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558025     93824992247845         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x31               49                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.To_Text_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555163` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 51, line 58: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x555555555152 <To_Text.To_Text_Next>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1c4              452                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558025     93824992247845         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555154     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 49 (in hex `0x31`).
- **Registers:**  `rdx` was `0x31` and is now `0x0`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 51, line 59: `div r11d`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x555555555154 <To_Text.To_Text_Next+2>:    div    r11d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558025     93824992247845         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
* rdx 0x2                2                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555157     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 452. It is divided by `r11d`, which is 10. Division gives two results: 452 : 10 = 45, remainder 2. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x1c4` and is now `0x2d`. `rdx` was `0x0` and is now `0x2`. `rip` was `0x555555555154` and is now `0x555555555157`. The instruction is 3 bytes long (`41 f7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 51, line 60: `add edx, '0'`

*make it a letter*

```text
(gdb) x/i $rip
=> 0x555555555157 <To_Text.To_Text_Next+5>:    add    edx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558025     93824992247845         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
* rdx 0x32               50                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `edx` held `2`. The processor calculates 2 + 48 = 50 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x2` and is now `0x32`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`83 c2 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 51, line 61: `dec r10`

*go one place back*

```text
(gdb) x/i $rip
=> 0x55555555515a <To_Text.To_Text_Next+8>:    dec    r10
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x555555558024     93824992247844         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x32               50                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515d     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `r10` held `0x555555558025`. `dec` subtracts 1, and now it holds `0x555555558024`.
- **Registers:**  `r10` was `0x555555558025` and is now `0x555555558024`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`49 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 51, line 62: `mov [r10], dl`

*store the letter*

```text
(gdb) x/i $rip
=> 0x55555555515d <To_Text.To_Text_Next+11>:    mov    BYTE PTR [r10],dl
(gdb) x/1xb 0x555555558024
0x555555558024:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558024     93824992247844         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x32               50                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555160     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/1xb 0x555555558024
0x555555558024:    0x32
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555558024`. That is the address: `0x555555558024`. That is the place that we call `Number+20`. It copies 1 byte from `dl` into the memory at `[r10]`. The number is 50 (in hex `0x32`). Before, the memory at `[r10]` held `0`. That old number is gone now. `dl` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555515d` and is now `0x555555555160`. The instruction is 3 bytes long (`41 88 12`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558024` (`Number+20`) were `00` and are now `32`. The lowest byte stands first.

#### Step 29 of 51, line 63: `cmp eax, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x555555555160 <To_Text.To_Text_Next+14>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558024     93824992247844         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x32               50                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555163     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `cmp` compares `eax`, which holds 45 (in hex `0x2d`), with the number `0`. Secretly it subtracts: 45 − 0 = 45. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 51, line 64: `jne .To_Text_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x555555555163 <To_Text.To_Text_Next+17>:    jne    0x555555555152 <To_Text.To_Text_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558024     93824992247844         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x32               50                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.To_Text_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555163` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 51, line 58: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x555555555152 <To_Text.To_Text_Next>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558024     93824992247844         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555154     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 50 (in hex `0x32`).
- **Registers:**  `rdx` was `0x32` and is now `0x0`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 51, line 59: `div r11d`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x555555555154 <To_Text.To_Text_Next+2>:    div    r11d
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558024     93824992247844         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
* rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555157     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 45. It is divided by `r11d`, which is 10. Division gives two results: 45 : 10 = 4, remainder 5. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x2d` and is now `0x4`. `rdx` was `0x0` and is now `0x5`. `rip` was `0x555555555154` and is now `0x555555555157`. The instruction is 3 bytes long (`41 f7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 51, line 60: `add edx, '0'`

*make it a letter*

```text
(gdb) x/i $rip
=> 0x555555555157 <To_Text.To_Text_Next+5>:    add    edx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558024     93824992247844         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
* rdx 0x35               53                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `edx` held `5`. The processor calculates 5 + 48 = 53 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x5` and is now `0x35`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`83 c2 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 51, line 61: `dec r10`

*go one place back*

```text
(gdb) x/i $rip
=> 0x55555555515a <To_Text.To_Text_Next+8>:    dec    r10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x555555558023     93824992247843         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x35               53                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515d     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `r10` held `0x555555558024`. `dec` subtracts 1, and now it holds `0x555555558023`.
- **Registers:**  `r10` was `0x555555558024` and is now `0x555555558023`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`49 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 51, line 62: `mov [r10], dl`

*store the letter*

```text
(gdb) x/i $rip
=> 0x55555555515d <To_Text.To_Text_Next+11>:    mov    BYTE PTR [r10],dl
(gdb) x/1xb 0x555555558023
0x555555558023:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558023     93824992247843         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x35               53                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555160     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/1xb 0x555555558023
0x555555558023:    0x35
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555558023`. That is the address: `0x555555558023`. That is the place that we call `Number+19`. It copies 1 byte from `dl` into the memory at `[r10]`. The number is 53 (in hex `0x35`). Before, the memory at `[r10]` held `0`. That old number is gone now. `dl` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555515d` and is now `0x555555555160`. The instruction is 3 bytes long (`41 88 12`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558023` (`Number+19`) were `00` and are now `35`. The lowest byte stands first.

#### Step 36 of 51, line 63: `cmp eax, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x555555555160 <To_Text.To_Text_Next+14>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558023     93824992247843         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x35               53                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555163     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `cmp` compares `eax`, which holds `4`, with the number `0`. Secretly it subtracts: 4 − 0 = 4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 51, line 64: `jne .To_Text_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x555555555163 <To_Text.To_Text_Next+17>:    jne    0x555555555152 <To_Text.To_Text_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558023     93824992247843         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x35               53                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.To_Text_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555163` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 51, line 58: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x555555555152 <To_Text.To_Text_Next>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558023     93824992247843         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555154     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 53 (in hex `0x35`).
- **Registers:**  `rdx` was `0x35` and is now `0x0`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 51, line 59: `div r11d`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x555555555154 <To_Text.To_Text_Next+2>:    div    r11d
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558023     93824992247843         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
* rdx 0x4                4                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555157     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 4. It is divided by `r11d`, which is 10. Division gives two results: 4 : 10 = 0, remainder 4. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x4` and is now `0x0`. `rdx` was `0x0` and is now `0x4`. `rip` was `0x555555555154` and is now `0x555555555157`. The instruction is 3 bytes long (`41 f7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 51, line 60: `add edx, '0'`

*make it a letter*

```text
(gdb) x/i $rip
=> 0x555555555157 <To_Text.To_Text_Next+5>:    add    edx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558023     93824992247843         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
* rdx 0x34               52                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `edx` held `4`. The processor calculates 4 + 48 = 52 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x4` and is now `0x34`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`83 c2 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 51, line 61: `dec r10`

*go one place back*

```text
(gdb) x/i $rip
=> 0x55555555515a <To_Text.To_Text_Next+8>:    dec    r10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x555555558022     93824992247842         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x34               52                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515d     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `r10` held `0x555555558023`. `dec` subtracts 1, and now it holds `0x555555558022`.
- **Registers:**  `r10` was `0x555555558023` and is now `0x555555558022`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`49 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 51, line 62: `mov [r10], dl`

*store the letter*

```text
(gdb) x/i $rip
=> 0x55555555515d <To_Text.To_Text_Next+11>:    mov    BYTE PTR [r10],dl
(gdb) x/1xb 0x555555558022
0x555555558022:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558022     93824992247842         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x34               52                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555160     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/1xb 0x555555558022
0x555555558022:    0x34
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555558022`. That is the address: `0x555555558022`. That is the place that we call `Number+18`. It copies 1 byte from `dl` into the memory at `[r10]`. The number is 52 (in hex `0x34`). Before, the memory at `[r10]` held `0`. That old number is gone now. `dl` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555515d` and is now `0x555555555160`. The instruction is 3 bytes long (`41 88 12`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558022` (`Number+18`) were `00` and are now `34`. The lowest byte stands first.

#### Step 43 of 51, line 63: `cmp eax, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x555555555160 <To_Text.To_Text_Next+14>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558022     93824992247842         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x34               52                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555163     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 51, line 64: `jne .To_Text_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x555555555163 <To_Text.To_Text_Next+17>:    jne    0x555555555152 <To_Text.To_Text_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558022     93824992247842         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x34               52                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555165     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555163` and is now `0x555555555165`. The instruction is 2 bytes long (`75 ed`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 51, line 65: `mov rax, r10`

*the text begins here*

```text
(gdb) x/i $rip
=> 0x555555555165 <To_Text.To_Text_Next+19>:    mov    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x555555558022     93824992247842         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558022     93824992247842         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x34               52                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555168     <To_Text.To_Text_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** It copies 8 bytes from `r10` into `rax`. The number is `0x555555558022`. Before, `rax` held `0`. That old number is gone now. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x555555558022`. `rip` was `0x555555555165` and is now `0x555555555168`. The instruction is 3 bytes long (`4c 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 51, line 66: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555168 <To_Text.To_Text_Next+22>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558022     93824992247842         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558022     93824992247842         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x34               52                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
  rdi 0xb09a             45210                  r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517f     <main+22>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555169
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555517f`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555168` and is now `0x55555555517f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `7f 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 47 of 51, line 82: `mov rdi, rax`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x55555555517f <main+22>:    mov    rdi,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558022     93824992247842         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x555555558022     93824992247842         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0xa                10                     ds     0x0                0
  rdx 0x34               52                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558028     93824992247848         r13 0x1                1                      fs     0x0                0
* rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555182     <main+25>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555169
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** It copies 8 bytes from `rax` into `rdi`. The number is `0x555555558022`. Before, `rdi` held 45210 (in hex `0xb09a`). That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0xb09a` and is now `0x555555558022`. `rip` was `0x55555555517f` and is now `0x555555555182`. The instruction is 3 bytes long (`48 89 c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 51, line 83: `call puts wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555182 <main+25>:    call   0x555555555030 <puts@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555187
(gdb) continue
(gdb) info registers
* rax 0x6                6                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x7ffff7e14750     140737352124240      * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x555555558022     93824992247842         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555187     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x5                5                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555169
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** It calls a function that we did not write: `puts wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555558022` and is now `0x6`. `rcx` was `0x555555557dc0` and is now `0x7ffff7e14750`. `rdx` was `0x34` and is now `0x7ffff7e14750`. `rsi` was `0x555555558028` and is now `0x555555558022`. `rdi` was `0x555555558022` and is now `0x7ffff7e13580`. `r8` was `0x7ffff7e12680` and is now `0x5`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x555555558022` and is now `0x1010`. `r11` was `0xa` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555182` and is now `0x555555555187`. The instruction is 5 bytes long (`e8 a9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 51, line 85: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558022     93824992247842         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555189     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x5                5                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555169
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `6`.
- **Registers:**  `rax` was `0x6` and is now `0x0`. `rip` was `0x555555555187` and is now `0x555555555189`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 51, line 86: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558022     93824992247842         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555518d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x5                5                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555169    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555189` and is now `0x55555555518d`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 51, line 87: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555518d <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558022     93824992247842         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x5                5                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555169
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0x724c8378fa59c293
(gdb) x/4xb 0x555555558010
0x555555558010:    0x9a    0xb0    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x55555555518d` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `codes.asm`: the source code

```nasm
;
; FILE: codes.asm
;
; DESCRIPTION:
; Shows the number of every letter of a text.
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
Phrase:
  db        "Hi, Ada!", 0                                       ; text to look at
Text:
  db        "%c  %3d  %02X", 10, 0                              ; line for one letter

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through a text byte by byte.
;
; @details rbx is the address of the letter.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Phrase]                                       ; load address of the text
.main_Next:
  movzx     esi, byte [rbx]                                     ; load one letter
  cmp       esi, 0                                              ; is this the end?
  je        .main_Pop_Registers                                 ; yes, stop
  mov       edx, esi                                            ; the same as a decimal number
  mov       ecx, esi                                            ; and as a hex number
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       rbx                                                 ; go to the next letter
  jmp       .main_Next                                          ; repeat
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
| 23       | `Phrase:`                                                 | A name for the memory that follows. In the code, `Phrase` is the address of its first byte, and `[Phrase]` is what lies there. |
| 24       | `db "Hi, Ada!", 0`                                        | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 25       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "%c %3d %02X", 10, 0`                                 | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `main:`                                                   | The function `main` begins here. What it does: Walks through a text byte by byte. |
| 43       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 44       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 45       | `lea rbx, [Phrase]`                                       | It works out the address of `Phrase` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 46       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 47       | `movzx esi, byte [rbx]`                                   | It copies the number in memory at the address in `rbx` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 48       | `cmp esi, 0`                                              | It compares the number in `esi` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 49       | `je .main_Pop_Registers`                                  | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 50       | `mov edx, esi`                                            | It copies the number in `esi` into `edx`. `esi` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 51       | `mov ecx, esi`                                            | It copies the number in `esi` into `ecx`. `esi` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 52       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 53       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 54       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 55       | `inc rbx`                                                 | It adds 1 to `rbx` (8 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 56       | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 57       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 58       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 59       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 60       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 66       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `codes` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK048
$ nasm -f elf64 codes.asm
$ gcc codes.o -o codes
$ gdb -q ./codes
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 48 codes
```

#### Step 1 of 88, line 44: `push rbx`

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
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 88, line 45: `lea rbx, [Phrase]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555141 <main+1>:    lea    rbx,[rip+0x2ec8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555148     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rbx`. This is the address of `Phrase`.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558010`. `rip` was `0x555555555141` and is now `0x555555555148`. The instruction is 7 bytes long (`48 8d 1d c8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 88, line 47: `movzx esi, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555148 <main.main_Next>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558010
0x555555558010:    0x48
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x48               72                     r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514b     <main.main_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558010
0x555555558010:    0x48
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Phrase`. It takes the small number 72 (in hex `0x48`) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 72 (in hex `0x48`).
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x48`. `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Phrase`): `48`. The lowest byte stands first. Reading does not change them.

#### Step 4 of 88, line 48: `cmp esi, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Next+3>:    cmp    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x48               72                     r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514e     <main.main_Next+6>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `esi`, which holds 72 (in hex `0x48`), with the number `0`. Secretly it subtracts: 72 − 0 = 72. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514e`. The instruction is 3 bytes long (`83 fe 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 88, line 49: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+6>:    je     0x555555555167 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x48               72                     r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 88, line 50: `mov edx, esi`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+8>:    mov    edx,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x48               72                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x48               72                     r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555152     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `edx`. The number is 72 (in hex `0x48`). Before, `edx` held `0xffffeb08` (with a sign that is -5368). That old number is gone now. `esi` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x48`. `rip` was `0x555555555150` and is now `0x555555555152`. The instruction is 2 bytes long (`89 f2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 88, line 51: `mov ecx, esi`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Next+10>:    mov    ecx,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
* rcx 0x48               72                     r11 0x203              515                    ds     0x0                0
  rdx 0x48               72                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x48               72                     r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `ecx`. The number is 72 (in hex `0x48`). Before, `ecx` held `0x55557dc0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x48`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`89 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 88, line 52: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+12>:    lea    rdi,[rip+0x2ebe]        # 0x555555558019
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x48               72                     r11 0x203              515                    ds     0x0                0
  rdx 0x48               72                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x48               72                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515b     <main.main_Next+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558019` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558019`. `rip` was `0x555555555154` and is now `0x55555555515b`. The instruction is 7 bytes long (`48 8d 3d be 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 88, line 53: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x48               72                     r11 0x203              515                    ds     0x0                0
  rdx 0x48               72                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x48               72                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515d     <main.main_Next+21>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x55555555515b` and is now `0x55555555515d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 88, line 54: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Next+21>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                   * r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555162     <main.main_Next+26>   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xb`. `rcx` was `0x48` and is now `0x0`. `rdx` was `0x48` and is now `0x0`. `rsi` was `0x48` and is now `0x2`. `rdi` was `0x555555558019` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555515d` and is now `0x555555555162`. The instruction is 5 bytes long (`e8 ce fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 88, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558011     93824992247825         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555165     <main.main_Next+29>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x555555558010`. `inc` adds 1, and now it holds `0x555555558011`.
- **Registers:**  `rbx` was `0x555555558010` and is now `0x555555558011`. `rip` was `0x555555555162` and is now `0x555555555165`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 88, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Next+29>:    jmp    0x555555555148 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558011     93824992247825         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555148     <main.main_Next>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555165` and is now `0x555555555148`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 88, line 47: `movzx esi, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555148 <main.main_Next>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558011
0x555555558011:    0x69
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558011     93824992247825         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x69               105                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514b     <main.main_Next+3>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558011
0x555555558011:    0x69
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558011`. That is the address: `0x555555558011`. That is the place that we call `Phrase+1`. It takes the small number 105 (in hex `0x69`) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 105 (in hex `0x69`).
- **Registers:**  `rsi` was `0x2` and is now `0x69`. `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558011` (`Phrase+1`): `69`. The lowest byte stands first. Reading does not change them.

#### Step 14 of 88, line 48: `cmp esi, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Next+3>:    cmp    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558011     93824992247825         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x69               105                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514e     <main.main_Next+6>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `esi`, which holds 105 (in hex `0x69`), with the number `0`. Secretly it subtracts: 105 − 0 = 105. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514e`. The instruction is 3 bytes long (`83 fe 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 88, line 49: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+6>:    je     0x555555555167 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558011     93824992247825         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x69               105                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next+8>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 88, line 50: `mov edx, esi`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+8>:    mov    edx,esi
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558011     93824992247825         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x69               105                    r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x69               105                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555152     <main.main_Next+10>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `edx`. The number is 105 (in hex `0x69`). Before, `edx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x69`. `rip` was `0x555555555150` and is now `0x555555555152`. The instruction is 2 bytes long (`89 f2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 88, line 51: `mov ecx, esi`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Next+10>:    mov    ecx,esi
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558011     93824992247825         r10 0x1010             4112                   ss     0x2b               43
* rcx 0x69               105                    r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x69               105                    r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x69               105                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+12>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `ecx`. The number is 105 (in hex `0x69`). Before, `ecx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x69`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`89 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 88, line 52: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+12>:    lea    rdi,[rip+0x2ebe]        # 0x555555558019
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558011     93824992247825         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x69               105                    r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x69               105                    r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x69               105                    r13 0x1                1                      fs     0x0                0
* rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515b     <main.main_Next+19>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558019` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558019`. `rip` was `0x555555555154` and is now `0x55555555515b`. The instruction is 7 bytes long (`48 8d 3d be 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 88, line 53: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558011     93824992247825         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x69               105                    r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x69               105                    r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x69               105                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515d     <main.main_Next+21>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x55555555515b` and is now `0x55555555515d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 88, line 54: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Next+21>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558011     93824992247825       * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555162     <main.main_Next+26>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xb`. `rcx` was `0x69` and is now `0x0`. `rdx` was `0x69` and is now `0x0`. `rsi` was `0x69` and is now `0x7fffffffe811`. `rdi` was `0x555555558019` and is now `0x7fffffffe7e0`. `r8` was `0xa` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555515d` and is now `0x555555555162`. The instruction is 5 bytes long (`e8 ce fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 88, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555165     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x555555558011`. `inc` adds 1, and now it holds `0x555555558012`.
- **Registers:**  `rbx` was `0x555555558011` and is now `0x555555558012`. `rip` was `0x555555555162` and is now `0x555555555165`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 88, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Next+29>:    jmp    0x555555555148 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555148     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555165` and is now `0x555555555148`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 88, line 47: `movzx esi, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555148 <main.main_Next>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558012
0x555555558012:    0x2c
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514b     <main.main_Next+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558012
0x555555558012:    0x2c
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558012`. That is the address: `0x555555558012`. That is the place that we call `Phrase+2`. It takes the small number 44 (in hex `0x2c`) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 44 (in hex `0x2c`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x2c`. `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558012` (`Phrase+2`): `2c`. The lowest byte stands first. Reading does not change them.

#### Step 24 of 88, line 48: `cmp esi, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Next+3>:    cmp    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514e     <main.main_Next+6>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `esi`, which holds 44 (in hex `0x2c`), with the number `0`. Secretly it subtracts: 44 − 0 = 44. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514e`. The instruction is 3 bytes long (`83 fe 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 88, line 49: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+6>:    je     0x555555555167 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 88, line 50: `mov edx, esi`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+8>:    mov    edx,esi
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x2c               44                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555152     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `edx`. The number is 44 (in hex `0x2c`). Before, `edx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2c`. `rip` was `0x555555555150` and is now `0x555555555152`. The instruction is 2 bytes long (`89 f2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 88, line 51: `mov ecx, esi`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Next+10>:    mov    ecx,esi
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
* rcx 0x2c               44                     r11 0x0                0                      ds     0x0                0
  rdx 0x2c               44                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `ecx`. The number is 44 (in hex `0x2c`). Before, `ecx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x2c`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`89 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 88, line 52: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+12>:    lea    rdi,[rip+0x2ebe]        # 0x555555558019
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x2c               44                     r11 0x0                0                      ds     0x0                0
  rdx 0x2c               44                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515b     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558019` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558019`. `rip` was `0x555555555154` and is now `0x55555555515b`. The instruction is 7 bytes long (`48 8d 3d be 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 88, line 53: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x2c               44                     r11 0x0                0                      ds     0x0                0
  rdx 0x2c               44                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2c               44                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515d     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x55555555515b` and is now `0x55555555515d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 88, line 54: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Next+21>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555162     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xb`. `rcx` was `0x2c` and is now `0x0`. `rdx` was `0x2c` and is now `0x0`. `rsi` was `0x2c` and is now `0x7fffffffe811`. `rdi` was `0x555555558019` and is now `0x7fffffffe7e0`. `rip` was `0x55555555515d` and is now `0x555555555162`. The instruction is 5 bytes long (`e8 ce fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 88, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558013     93824992247827         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555165     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x555555558012`. `inc` adds 1, and now it holds `0x555555558013`.
- **Registers:**  `rbx` was `0x555555558012` and is now `0x555555558013`. `rip` was `0x555555555162` and is now `0x555555555165`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 88, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Next+29>:    jmp    0x555555555148 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558013     93824992247827         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555148     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555165` and is now `0x555555555148`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 88, line 47: `movzx esi, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555148 <main.main_Next>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558013
0x555555558013:    0x20
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558013     93824992247827         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x20               32                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514b     <main.main_Next+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558013
0x555555558013:    0x20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558013`. That is the address: `0x555555558013`. That is the place that we call `Phrase+3`. It takes the small number 32 (in hex `0x20`) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 32 (in hex `0x20`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x20`. `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558013` (`Phrase+3`): `20`. The lowest byte stands first. Reading does not change them.

#### Step 34 of 88, line 48: `cmp esi, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Next+3>:    cmp    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558013     93824992247827         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x20               32                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514e     <main.main_Next+6>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `esi`, which holds 32 (in hex `0x20`), with the number `0`. Secretly it subtracts: 32 − 0 = 32. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514e`. The instruction is 3 bytes long (`83 fe 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 88, line 49: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+6>:    je     0x555555555167 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558013     93824992247827         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x20               32                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 88, line 50: `mov edx, esi`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+8>:    mov    edx,esi
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558013     93824992247827         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x20               32                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x20               32                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555152     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `edx`. The number is 32 (in hex `0x20`). Before, `edx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x20`. `rip` was `0x555555555150` and is now `0x555555555152`. The instruction is 2 bytes long (`89 f2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 88, line 51: `mov ecx, esi`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Next+10>:    mov    ecx,esi
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558013     93824992247827         r10 0x1                1                      ss     0x2b               43
* rcx 0x20               32                     r11 0x0                0                      ds     0x0                0
  rdx 0x20               32                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x20               32                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `ecx`. The number is 32 (in hex `0x20`). Before, `ecx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x20`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`89 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 88, line 52: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+12>:    lea    rdi,[rip+0x2ebe]        # 0x555555558019
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558013     93824992247827         r10 0x1                1                      ss     0x2b               43
  rcx 0x20               32                     r11 0x0                0                      ds     0x0                0
  rdx 0x20               32                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x20               32                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515b     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558019` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558019`. `rip` was `0x555555555154` and is now `0x55555555515b`. The instruction is 7 bytes long (`48 8d 3d be 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 88, line 53: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558013     93824992247827         r10 0x1                1                      ss     0x2b               43
  rcx 0x20               32                     r11 0x0                0                      ds     0x0                0
  rdx 0x20               32                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x20               32                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515d     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x55555555515b` and is now `0x55555555515d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 88, line 54: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Next+21>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558013     93824992247827         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555162     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xb`. `rcx` was `0x20` and is now `0x0`. `rdx` was `0x20` and is now `0x0`. `rsi` was `0x20` and is now `0x7fffffffe811`. `rdi` was `0x555555558019` and is now `0x7fffffffe7e0`. `rip` was `0x55555555515d` and is now `0x555555555162`. The instruction is 5 bytes long (`e8 ce fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 88, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555165     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x555555558013`. `inc` adds 1, and now it holds `0x555555558014`.
- **Registers:**  `rbx` was `0x555555558013` and is now `0x555555558014`. `rip` was `0x555555555162` and is now `0x555555555165`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 88, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Next+29>:    jmp    0x555555555148 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555148     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555165` and is now `0x555555555148`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 88, line 47: `movzx esi, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555148 <main.main_Next>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558014
0x555555558014:    0x41
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514b     <main.main_Next+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558014
0x555555558014:    0x41
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014`. That is the address: `0x555555558014`. That is the place that we call `Phrase+4`. It takes the small number 65 (in hex `0x41`) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 65 (in hex `0x41`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x41`. `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Phrase+4`): `41`. The lowest byte stands first. Reading does not change them.

#### Step 44 of 88, line 48: `cmp esi, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Next+3>:    cmp    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514e     <main.main_Next+6>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `esi`, which holds 65 (in hex `0x41`), with the number `0`. Secretly it subtracts: 65 − 0 = 65. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514e`. The instruction is 3 bytes long (`83 fe 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 88, line 49: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+6>:    je     0x555555555167 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 88, line 50: `mov edx, esi`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+8>:    mov    edx,esi
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x41               65                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555152     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `edx`. The number is 65 (in hex `0x41`). Before, `edx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x41`. `rip` was `0x555555555150` and is now `0x555555555152`. The instruction is 2 bytes long (`89 f2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 88, line 51: `mov ecx, esi`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Next+10>:    mov    ecx,esi
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
* rcx 0x41               65                     r11 0x0                0                      ds     0x0                0
  rdx 0x41               65                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `ecx`. The number is 65 (in hex `0x41`). Before, `ecx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x41`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`89 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 88, line 52: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+12>:    lea    rdi,[rip+0x2ebe]        # 0x555555558019
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x41               65                     r11 0x0                0                      ds     0x0                0
  rdx 0x41               65                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515b     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558019` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558019`. `rip` was `0x555555555154` and is now `0x55555555515b`. The instruction is 7 bytes long (`48 8d 3d be 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 88, line 53: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x41               65                     r11 0x0                0                      ds     0x0                0
  rdx 0x41               65                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515d     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x55555555515b` and is now `0x55555555515d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 88, line 54: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Next+21>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555162     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xb`. `rcx` was `0x41` and is now `0x0`. `rdx` was `0x41` and is now `0x0`. `rsi` was `0x41` and is now `0x7fffffffe811`. `rdi` was `0x555555558019` and is now `0x7fffffffe7e0`. `rip` was `0x55555555515d` and is now `0x555555555162`. The instruction is 5 bytes long (`e8 ce fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 88, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558015     93824992247829         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555165     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x555555558014`. `inc` adds 1, and now it holds `0x555555558015`.
- **Registers:**  `rbx` was `0x555555558014` and is now `0x555555558015`. `rip` was `0x555555555162` and is now `0x555555555165`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 88, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Next+29>:    jmp    0x555555555148 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558015     93824992247829         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555148     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555165` and is now `0x555555555148`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 88, line 47: `movzx esi, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555148 <main.main_Next>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558015
0x555555558015:    0x64
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558015     93824992247829         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514b     <main.main_Next+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558015
0x555555558015:    0x64
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558015`. That is the address: `0x555555558015`. That is the place that we call `Phrase+5`. It takes the small number 100 (in hex `0x64`) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 100 (in hex `0x64`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x64`. `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558015` (`Phrase+5`): `64`. The lowest byte stands first. Reading does not change them.

#### Step 54 of 88, line 48: `cmp esi, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Next+3>:    cmp    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558015     93824992247829         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514e     <main.main_Next+6>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `esi`, which holds 100 (in hex `0x64`), with the number `0`. Secretly it subtracts: 100 − 0 = 100. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514e`. The instruction is 3 bytes long (`83 fe 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 88, line 49: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+6>:    je     0x555555555167 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558015     93824992247829         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 88, line 50: `mov edx, esi`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+8>:    mov    edx,esi
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558015     93824992247829         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x64               100                    r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555152     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `edx`. The number is 100 (in hex `0x64`). Before, `edx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x64`. `rip` was `0x555555555150` and is now `0x555555555152`. The instruction is 2 bytes long (`89 f2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 88, line 51: `mov ecx, esi`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Next+10>:    mov    ecx,esi
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558015     93824992247829         r10 0x1                1                      ss     0x2b               43
* rcx 0x64               100                    r11 0x0                0                      ds     0x0                0
  rdx 0x64               100                    r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `ecx`. The number is 100 (in hex `0x64`). Before, `ecx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x64`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`89 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 88, line 52: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+12>:    lea    rdi,[rip+0x2ebe]        # 0x555555558019
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558015     93824992247829         r10 0x1                1                      ss     0x2b               43
  rcx 0x64               100                    r11 0x0                0                      ds     0x0                0
  rdx 0x64               100                    r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
* rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515b     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558019` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558019`. `rip` was `0x555555555154` and is now `0x55555555515b`. The instruction is 7 bytes long (`48 8d 3d be 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 88, line 53: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558015     93824992247829         r10 0x1                1                      ss     0x2b               43
  rcx 0x64               100                    r11 0x0                0                      ds     0x0                0
  rdx 0x64               100                    r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515d     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x55555555515b` and is now `0x55555555515d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 88, line 54: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Next+21>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558015     93824992247829         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555162     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xb`. `rcx` was `0x64` and is now `0x0`. `rdx` was `0x64` and is now `0x0`. `rsi` was `0x64` and is now `0x7fffffffe811`. `rdi` was `0x555555558019` and is now `0x7fffffffe7e0`. `rip` was `0x55555555515d` and is now `0x555555555162`. The instruction is 5 bytes long (`e8 ce fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 88, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555165     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x555555558015`. `inc` adds 1, and now it holds `0x555555558016`.
- **Registers:**  `rbx` was `0x555555558015` and is now `0x555555558016`. `rip` was `0x555555555162` and is now `0x555555555165`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 88, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Next+29>:    jmp    0x555555555148 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555148     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555165` and is now `0x555555555148`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 88, line 47: `movzx esi, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555148 <main.main_Next>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558016
0x555555558016:    0x61
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x61               97                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514b     <main.main_Next+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558016
0x555555558016:    0x61
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558016`. That is the address: `0x555555558016`. That is the place that we call `Phrase+6`. It takes the small number 97 (in hex `0x61`) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 97 (in hex `0x61`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x61`. `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558016` (`Phrase+6`): `61`. The lowest byte stands first. Reading does not change them.

#### Step 64 of 88, line 48: `cmp esi, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Next+3>:    cmp    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x61               97                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514e     <main.main_Next+6>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `esi`, which holds 97 (in hex `0x61`), with the number `0`. Secretly it subtracts: 97 − 0 = 97. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514e`. The instruction is 3 bytes long (`83 fe 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 88, line 49: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+6>:    je     0x555555555167 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x61               97                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 88, line 50: `mov edx, esi`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+8>:    mov    edx,esi
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x61               97                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x61               97                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555152     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `edx`. The number is 97 (in hex `0x61`). Before, `edx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x61`. `rip` was `0x555555555150` and is now `0x555555555152`. The instruction is 2 bytes long (`89 f2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 88, line 51: `mov ecx, esi`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Next+10>:    mov    ecx,esi
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
* rcx 0x61               97                     r11 0x0                0                      ds     0x0                0
  rdx 0x61               97                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x61               97                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `ecx`. The number is 97 (in hex `0x61`). Before, `ecx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x61`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`89 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 88, line 52: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+12>:    lea    rdi,[rip+0x2ebe]        # 0x555555558019
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x61               97                     r11 0x0                0                      ds     0x0                0
  rdx 0x61               97                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x61               97                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515b     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558019` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558019`. `rip` was `0x555555555154` and is now `0x55555555515b`. The instruction is 7 bytes long (`48 8d 3d be 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 88, line 53: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x61               97                     r11 0x0                0                      ds     0x0                0
  rdx 0x61               97                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x61               97                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515d     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x55555555515b` and is now `0x55555555515d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 88, line 54: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Next+21>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555162     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xb`. `rcx` was `0x61` and is now `0x0`. `rdx` was `0x61` and is now `0x0`. `rsi` was `0x61` and is now `0x7fffffffe811`. `rdi` was `0x555555558019` and is now `0x7fffffffe7e0`. `rip` was `0x55555555515d` and is now `0x555555555162`. The instruction is 5 bytes long (`e8 ce fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 71 of 88, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558017     93824992247831         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555165     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x555555558016`. `inc` adds 1, and now it holds `0x555555558017`.
- **Registers:**  `rbx` was `0x555555558016` and is now `0x555555558017`. `rip` was `0x555555555162` and is now `0x555555555165`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 88, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Next+29>:    jmp    0x555555555148 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558017     93824992247831         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555148     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555165` and is now `0x555555555148`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 88, line 47: `movzx esi, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555148 <main.main_Next>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558017
0x555555558017:    0x21
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558017     93824992247831         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x21               33                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514b     <main.main_Next+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558017
0x555555558017:    0x21
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558017`. That is the address: `0x555555558017`. That is the place that we call `Phrase+7`. It takes the small number 33 (in hex `0x21`) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 33 (in hex `0x21`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x21`. `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558017` (`Phrase+7`): `21`. The lowest byte stands first. Reading does not change them.

#### Step 74 of 88, line 48: `cmp esi, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Next+3>:    cmp    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558017     93824992247831         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x21               33                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514e     <main.main_Next+6>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `esi`, which holds 33 (in hex `0x21`), with the number `0`. Secretly it subtracts: 33 − 0 = 33. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514e`. The instruction is 3 bytes long (`83 fe 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 88, line 49: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+6>:    je     0x555555555167 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558017     93824992247831         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x21               33                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`74 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 88, line 50: `mov edx, esi`

*the same as a decimal number*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+8>:    mov    edx,esi
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558017     93824992247831         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x21               33                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x21               33                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555152     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `edx`. The number is 33 (in hex `0x21`). Before, `edx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x21`. `rip` was `0x555555555150` and is now `0x555555555152`. The instruction is 2 bytes long (`89 f2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 88, line 51: `mov ecx, esi`

*and as a hex number*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Next+10>:    mov    ecx,esi
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558017     93824992247831         r10 0x1                1                      ss     0x2b               43
* rcx 0x21               33                     r11 0x0                0                      ds     0x0                0
  rdx 0x21               33                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x21               33                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `ecx`. The number is 33 (in hex `0x21`). Before, `ecx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x21`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`89 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 88, line 52: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+12>:    lea    rdi,[rip+0x2ebe]        # 0x555555558019
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558017     93824992247831         r10 0x1                1                      ss     0x2b               43
  rcx 0x21               33                     r11 0x0                0                      ds     0x0                0
  rdx 0x21               33                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x21               33                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515b     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558019` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558019`. `rip` was `0x555555555154` and is now `0x55555555515b`. The instruction is 7 bytes long (`48 8d 3d be 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 88, line 53: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558017     93824992247831         r10 0x1                1                      ss     0x2b               43
  rcx 0x21               33                     r11 0x0                0                      ds     0x0                0
  rdx 0x21               33                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x21               33                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515d     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x55555555515b` and is now `0x55555555515d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 88, line 54: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Next+21>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558017     93824992247831         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555162     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xb`. `rcx` was `0x21` and is now `0x0`. `rdx` was `0x21` and is now `0x0`. `rsi` was `0x21` and is now `0x7fffffffe811`. `rdi` was `0x555555558019` and is now `0x7fffffffe7e0`. `rip` was `0x55555555515d` and is now `0x555555555162`. The instruction is 5 bytes long (`e8 ce fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 81 of 88, line 55: `inc rbx`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+26>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555165     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `rbx` held `0x555555558017`. `inc` adds 1, and now it holds `0x555555558018`.
- **Registers:**  `rbx` was `0x555555558017` and is now `0x555555558018`. `rip` was `0x555555555162` and is now `0x555555555165`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 88, line 56: `jmp .main_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Next+29>:    jmp    0x555555555148 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555148     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555165` and is now `0x555555555148`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 88, line 47: `movzx esi, byte [rbx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555148 <main.main_Next>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558018
0x555555558018:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514b     <main.main_Next+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558018
0x555555558018:    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558018`. That is the address: `0x555555558018`. That is the place that we call `Phrase+8`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x0`. `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Phrase+8`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 84 of 88, line 48: `cmp esi, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Next+3>:    cmp    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514e     <main.main_Next+6>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `esi`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514e`. The instruction is 3 bytes long (`83 fe 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 88, line 49: `je .main_Pop_Registers`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+6>:    je     0x555555555167 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555167     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Pop_Registers`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555167`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 88, line 58: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558018     93824992247832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555169     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 88, line 59: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555516a     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x555555558018` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555169` and is now `0x55555555516a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 88 of 88, line 60: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555516a <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0xa87cb087280927ed
(gdb) x/24xb 0x555555558010
0x555555558010:    0x48    0x69    0x2c    0x20    0x41    0x64    0x61    0x21
0x555555558018:    0x00    0x25    0x63    0x20    0x20    0x25    0x33    0x64
0x555555558020:    0x20    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x55555555516a` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `upper.asm`: the source code

```nasm
;
; FILE: upper.asm
;
; DESCRIPTION:
; Makes all letters of a text large.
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
Phrase:
  db        "Level 7: the server room", 10, 0                   ; text to change

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes all letters of a text large.
;
; @details It changes the text itself. Only a to z are touched.
;
; @param   rdi  address of the text
; @retval  None
;
To_Upper:
.To_Upper_Next:
  movzx     eax, byte [rdi]                                     ; load one letter
  cmp       eax, 0                                              ; is this the end?
  je        .To_Upper_Done                                      ; yes, stop
  cmp       eax, 'a'                                            ; is it before a?
  jb        .To_Upper_Skip                                      ; then leave it alone
  cmp       eax, 'z'                                            ; is it behind z?
  ja        .To_Upper_Skip                                      ; then leave it alone
  and       byte [rdi], ~32                                     ; clear bit 5
.To_Upper_Skip:
  inc       rdi                                                 ; go to the next letter
  jmp       .To_Upper_Next                                      ; repeat
.To_Upper_Done:
  ret                                                           ; return to caller

;
; @brief   Changes a text and shows it.
;
; @details The text lies in .data, so it can be changed.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Phrase]                                       ; load address of the text
  call      To_Upper                                            ; change it
  lea       rdi, [Phrase]                                       ; load address of the line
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
| 23       | `Phrase:`                                                 | A name for the memory that follows. In the code, `Phrase` is the address of its first byte, and `[Phrase]` is what lies there. |
| 24       | `db "Level 7: the server room", 10, 0`                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `To_Upper:`                                               | The function `To_Upper` begins here. What it does: Makes all letters of a text large. |
| 41       | `.To_Upper_Next:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Upper_Next`. |
| 42       | `movzx eax, byte [rdi]`                                   | It copies the number in memory at the address in `rdi` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 43       | `cmp eax, 0`                                              | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 44       | `je .To_Upper_Done`                                       | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.To_Upper_Done`. If no, it simply goes on with the next line. |
| 45       | `cmp eax, 'a'`                                            | It compares the number in `eax` (4 bytes) with the letter a (code 97). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 46       | `jb .To_Upper_Skip`                                       | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.To_Upper_Skip`. If no, it simply goes on with the next line. |
| 47       | `cmp eax, 'z'`                                            | It compares the number in `eax` (4 bytes) with the letter z (code 122). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 48       | `ja .To_Upper_Skip`                                       | It asks: was the first number above the second, without a sign? The flags know it: yes means CF is 0 and ZF is 0. If yes, the program goes on at `.To_Upper_Skip`. If no, it simply goes on with the next line. |
| 49       | `and byte [rdi], ~32`                                     | It keeps the bits of the memory at the address in `rdi` where the number `~32` also has a 1, and sets all others to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 50       | `.To_Upper_Skip:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Upper_Skip`. |
| 51       | `inc rdi`                                                 | It adds 1 to `rdi` (8 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 52       | `jmp .To_Upper_Next`                                      | It jumps to `.To_Upper_Next`, always, without a question. The program goes on there. No flag changes. |
| 53       | `.To_Upper_Done:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Upper_Done`. |
| 54       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 64       | `main:`                                                   | The function `main` begins here. What it does: Changes a text and shows it. |
| 65       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 66       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 67       | `lea rdi, [Phrase]`                                       | It works out the address of `Phrase` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `call To_Upper`                                           | It calls the function `To_Upper`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `To_Upper`. When `To_Upper` is done, its `ret` comes back to the next line. What `To_Upper` does: Makes all letters of a text large. |
| 69       | `lea rdi, [Phrase]`                                       | It works out the address of `Phrase` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 71       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 72       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 73       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 74       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 75       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 81       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `upper` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK048
$ nasm -f elf64 upper.asm
$ gcc upper.o -o upper
$ gdb -q ./upper
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555515b in main ()
(gdb) x/i $rip
=> 0x55555555515b <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 48 upper
```

#### Step 1 of 239, line 66: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555515b <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515f     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 − 8 = 0x7fffffffe9c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x55555555515b` and is now `0x55555555515f`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 239, line 67: `lea rdi, [Phrase]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x55555555515f <main+4>:    lea    rdi,[rip+0x2eaa]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555166     <main+11>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515b
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Phrase`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x55555555515f` and is now `0x555555555166`. The instruction is 7 bytes long (`48 8d 3d aa 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 239, line 68: `call To_Upper`

*change it*

```text
(gdb) x/i $rip
=> 0x555555555166 <main+11>:    call   0x555555555140 <To_Upper.To_Upper_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555140     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555516b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `To_Upper`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555166` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `6b 51 55 55 55 55 00 00`. As a number that is `0x55555555516b`.

#### Step 4 of 239, line 42: `movzx eax, byte [rdi]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555140 <To_Upper.To_Upper_Next>:    movzx  eax,BYTE PTR [rdi]
(gdb) x/1xb 0x555555558010
0x555555558010:    0x4c
(gdb) stepi
(gdb) info registers
* rax 0x4c               76                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555143     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/1xb 0x555555558010
0x555555558010:    0x4c
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Phrase`. It takes the small number 76 (in hex `0x4c`) from the memory at `[rdi]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 76 (in hex `0x4c`).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x4c`. `rip` was `0x555555555140` and is now `0x555555555143`. The instruction is 3 bytes long (`0f b6 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Phrase`): `4c`. The lowest byte stands first. Reading does not change them.

#### Step 5 of 239, line 43: `cmp eax, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555143 <To_Upper.To_Upper_Next+3>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x4c               76                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555146     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 76 (in hex `0x4c`), with the number `0`. Secretly it subtracts: 76 − 0 = 76. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555143` and is now `0x555555555146`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 239, line 44: `je .To_Upper_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555146 <To_Upper.To_Upper_Next+6>:    je     0x55555555515a <To_Upper.To_Upper_Done>
(gdb) stepi
(gdb) info registers
  rax 0x4c               76                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555148     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555146` and is now `0x555555555148`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 239, line 45: `cmp eax, 'a'`

*is it before a?*

```text
(gdb) x/i $rip
=> 0x555555555148 <To_Upper.To_Upper_Next+8>:    cmp    eax,0x61
(gdb) stepi
(gdb) info registers
  rax 0x4c               76                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514b     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 76 (in hex `0x4c`), with the number 97 (in hex `0x61`). Secretly it subtracts: 76 − 97 = -21. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`83 f8 61`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 239, line 46: `jb .To_Upper_Skip`

*then leave it alone*

```text
(gdb) x/i $rip
=> 0x55555555514b <To_Upper.To_Upper_Next+11>:    jb     0x555555555155 <To_Upper.To_Upper_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x4c               76                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555155     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.To_Upper_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x555555555155`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 239, line 51: `inc rdi`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x555555555155 <To_Upper.To_Upper_Skip>:    inc    rdi
(gdb) stepi
(gdb) info registers
  rax 0x4c               76                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555158     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `rdi` held `0x555555558010`. `inc` adds 1, and now it holds `0x555555558011`.
- **Registers:**  `rdi` was `0x555555558010` and is now `0x555555558011`. `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`48 ff c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 239, line 52: `jmp .To_Upper_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555158 <To_Upper.To_Upper_Skip+3>:    jmp    0x555555555140 <To_Upper.To_Upper_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4c               76                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555140     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.To_Upper_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555158` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 239, line 42: `movzx eax, byte [rdi]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555140 <To_Upper.To_Upper_Next>:    movzx  eax,BYTE PTR [rdi]
(gdb) x/1xb 0x555555558011
0x555555558011:    0x65
(gdb) stepi
(gdb) info registers
* rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555143     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/1xb 0x555555558011
0x555555558011:    0x65
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558011`. That is the address: `0x555555558011`. That is the place that we call `Phrase+1`. It takes the small number 101 (in hex `0x65`) from the memory at `[rdi]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 101 (in hex `0x65`).
- **Registers:**  `rax` was `0x4c` and is now `0x65`. `rip` was `0x555555555140` and is now `0x555555555143`. The instruction is 3 bytes long (`0f b6 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558011` (`Phrase+1`): `65`. The lowest byte stands first. Reading does not change them.

#### Step 12 of 239, line 43: `cmp eax, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555143 <To_Upper.To_Upper_Next+3>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555146     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with the number `0`. Secretly it subtracts: 101 − 0 = 101. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555143` and is now `0x555555555146`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 239, line 44: `je .To_Upper_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555146 <To_Upper.To_Upper_Next+6>:    je     0x55555555515a <To_Upper.To_Upper_Done>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555148     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555146` and is now `0x555555555148`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 239, line 45: `cmp eax, 'a'`

*is it before a?*

```text
(gdb) x/i $rip
=> 0x555555555148 <To_Upper.To_Upper_Next+8>:    cmp    eax,0x61
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514b     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with the number 97 (in hex `0x61`). Secretly it subtracts: 101 − 97 = 4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`83 f8 61`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 239, line 46: `jb .To_Upper_Skip`

*then leave it alone*

```text
(gdb) x/i $rip
=> 0x55555555514b <To_Upper.To_Upper_Next+11>:    jb     0x555555555155 <To_Upper.To_Upper_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514d     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514d`. The instruction is 2 bytes long (`72 08`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 239, line 47: `cmp eax, 'z'`

*is it behind z?*

```text
(gdb) x/i $rip
=> 0x55555555514d <To_Upper.To_Upper_Next+13>:    cmp    eax,0x7a
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555150     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with the number 122 (in hex `0x7a`). Secretly it subtracts: 101 − 122 = -21. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514d` and is now `0x555555555150`. The instruction is 3 bytes long (`83 f8 7a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 239, line 48: `ja .To_Upper_Skip`

*then leave it alone*

```text
(gdb) x/i $rip
=> 0x555555555150 <To_Upper.To_Upper_Next+16>:    ja     0x555555555155 <To_Upper.To_Upper_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555152     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x65    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555150` and is now `0x555555555152`. The instruction is 2 bytes long (`77 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 239, line 49: `and byte [rdi], ~32`

*clear bit 5*

```text
(gdb) x/i $rip
=> 0x555555555152 <To_Upper.To_Upper_Next+18>:    and    BYTE PTR [rdi],0xdf
(gdb) x/1xb 0x555555558011
0x555555558011:    0x65
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555155     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/1xb 0x555555558011
0x555555558011:    0x45
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558011`. That is the address: `0x555555558011`. That is the place that we call `Phrase+1`. It works on each pair of bits. The result bit is 1 only if both bits are 1. `01100101 first11011111 second01000101 result = 69`
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555155`. The instruction is 3 bytes long (`80 27 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558011` (`Phrase+1`) were `65` and are now `45`. The lowest byte stands first.

#### Step 19 of 239, line 51: `inc rdi`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x555555555155 <To_Upper.To_Upper_Skip>:    inc    rdi
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555158     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `rdi` held `0x555555558011`. `inc` adds 1, and now it holds `0x555555558012`.
- **Registers:**  `rdi` was `0x555555558011` and is now `0x555555558012`. `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`48 ff c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 239, line 52: `jmp .To_Upper_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555158 <To_Upper.To_Upper_Skip+3>:    jmp    0x555555555140 <To_Upper.To_Upper_Next>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555140     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.To_Upper_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555158` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 239, line 42: `movzx eax, byte [rdi]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555140 <To_Upper.To_Upper_Next>:    movzx  eax,BYTE PTR [rdi]
(gdb) x/1xb 0x555555558012
0x555555558012:    0x76
(gdb) stepi
(gdb) info registers
* rax 0x76               118                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555143     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/1xb 0x555555558012
0x555555558012:    0x76
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558012`. That is the address: `0x555555558012`. That is the place that we call `Phrase+2`. It takes the small number 118 (in hex `0x76`) from the memory at `[rdi]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 118 (in hex `0x76`).
- **Registers:**  `rax` was `0x65` and is now `0x76`. `rip` was `0x555555555140` and is now `0x555555555143`. The instruction is 3 bytes long (`0f b6 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558012` (`Phrase+2`): `76`. The lowest byte stands first. Reading does not change them.

#### Step 22 of 239, line 43: `cmp eax, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555143 <To_Upper.To_Upper_Next+3>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555146     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 118 (in hex `0x76`), with the number `0`. Secretly it subtracts: 118 − 0 = 118. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555143` and is now `0x555555555146`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 239, line 44: `je .To_Upper_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555146 <To_Upper.To_Upper_Next+6>:    je     0x55555555515a <To_Upper.To_Upper_Done>
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555148     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555146` and is now `0x555555555148`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 239, line 45: `cmp eax, 'a'`

*is it before a?*

```text
(gdb) x/i $rip
=> 0x555555555148 <To_Upper.To_Upper_Next+8>:    cmp    eax,0x61
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514b     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 118 (in hex `0x76`), with the number 97 (in hex `0x61`). Secretly it subtracts: 118 − 97 = 21. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`83 f8 61`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 239, line 46: `jb .To_Upper_Skip`

*then leave it alone*

```text
(gdb) x/i $rip
=> 0x55555555514b <To_Upper.To_Upper_Next+11>:    jb     0x555555555155 <To_Upper.To_Upper_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514d     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514d`. The instruction is 2 bytes long (`72 08`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 239, line 47: `cmp eax, 'z'`

*is it behind z?*

```text
(gdb) x/i $rip
=> 0x55555555514d <To_Upper.To_Upper_Next+13>:    cmp    eax,0x7a
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555150     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 118 (in hex `0x76`), with the number 122 (in hex `0x7a`). Secretly it subtracts: 118 − 122 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514d` and is now `0x555555555150`. The instruction is 3 bytes long (`83 f8 7a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 239, line 48: `ja .To_Upper_Skip`

*then leave it alone*

```text
(gdb) x/i $rip
=> 0x555555555150 <To_Upper.To_Upper_Next+16>:    ja     0x555555555155 <To_Upper.To_Upper_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555152     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x76    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555150` and is now `0x555555555152`. The instruction is 2 bytes long (`77 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 239, line 49: `and byte [rdi], ~32`

*clear bit 5*

```text
(gdb) x/i $rip
=> 0x555555555152 <To_Upper.To_Upper_Next+18>:    and    BYTE PTR [rdi],0xdf
(gdb) x/1xb 0x555555558012
0x555555558012:    0x76
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555155     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/1xb 0x555555558012
0x555555558012:    0x56
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558012`. That is the address: `0x555555558012`. That is the place that we call `Phrase+2`. It works on each pair of bits. The result bit is 1 only if both bits are 1. `01110110 first11011111 second01010110 result = 86`
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555155`. The instruction is 3 bytes long (`80 27 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558012` (`Phrase+2`) were `76` and are now `56`. The lowest byte stands first.

#### Step 29 of 239, line 51: `inc rdi`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x555555555155 <To_Upper.To_Upper_Skip>:    inc    rdi
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555158     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `rdi` held `0x555555558012`. `inc` adds 1, and now it holds `0x555555558013`.
- **Registers:**  `rdi` was `0x555555558012` and is now `0x555555558013`. `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`48 ff c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 239, line 52: `jmp .To_Upper_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555158 <To_Upper.To_Upper_Skip+3>:    jmp    0x555555555140 <To_Upper.To_Upper_Next>
(gdb) stepi
(gdb) info registers
  rax 0x76               118                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555140     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.To_Upper_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555158` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 239, line 42: `movzx eax, byte [rdi]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555140 <To_Upper.To_Upper_Next>:    movzx  eax,BYTE PTR [rdi]
(gdb) x/1xb 0x555555558013
0x555555558013:    0x65
(gdb) stepi
(gdb) info registers
* rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555143     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/1xb 0x555555558013
0x555555558013:    0x65
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558013`. That is the address: `0x555555558013`. That is the place that we call `Phrase+3`. It takes the small number 101 (in hex `0x65`) from the memory at `[rdi]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 101 (in hex `0x65`).
- **Registers:**  `rax` was `0x76` and is now `0x65`. `rip` was `0x555555555140` and is now `0x555555555143`. The instruction is 3 bytes long (`0f b6 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558013` (`Phrase+3`): `65`. The lowest byte stands first. Reading does not change them.

#### Step 32 of 239, line 43: `cmp eax, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555143 <To_Upper.To_Upper_Next+3>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555146     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with the number `0`. Secretly it subtracts: 101 − 0 = 101. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555143` and is now `0x555555555146`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 239, line 44: `je .To_Upper_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555146 <To_Upper.To_Upper_Next+6>:    je     0x55555555515a <To_Upper.To_Upper_Done>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555148     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555146` and is now `0x555555555148`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 239, line 45: `cmp eax, 'a'`

*is it before a?*

```text
(gdb) x/i $rip
=> 0x555555555148 <To_Upper.To_Upper_Next+8>:    cmp    eax,0x61
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514b     <To_Upper.To_Upper_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515b    0x00007fffffffea30
(gdb) x/26xb 0x555555558010
0x555555558010:    0x4c    0x45    0x56    0x65    0x6c    0x20    0x37    0x3a
0x555555558018:    0x20    0x74    0x68    0x65    0x20    0x73    0x65    0x72
0x555555558020:    0x76    0x65    0x72    0x20    0x72    0x6f    0x6f    0x6d
0x555555558028:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with the number 97 (in hex `0x61`). Secretly it subtracts: 101 − 97 = 4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`83 f8 61`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 34 of the 239 steps of `upper`.** You find all of them in the extra book [35-text.pdf](../textbook/steps/35-text.pdf).

---

## More Programs

The extra book [35-text.pdf](../textbook/steps/35-text.pdf) shows the steps of the other programs of this chapter, too: `broken` (9), `digits6` (50), `fixed` (9), `length8` (102), `order` (66), `palindrome` (68), `secret` (518).

[Back to Week 48](WEEK048.md)
