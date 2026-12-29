# Week 5a: Every Line and Every Step in GDB

This is the second notebook of [Week 5](WEEK005.md), *Gates: Building NOT and NAND from Transistors*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `gates.asm`: the source code

```nasm
;
; FILE: gates.asm
;
; DESCRIPTION:
; Builds AND, OR and XOR from nothing but NAND gates.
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
Text_Title:
  db        "a  b  nand and  or   xor", 10, 0                   ; names of the columns
Text_Inputs:
  db        "%d  %d  ", 0                                       ; the two inputs
Text_Bit:
  db        "%d    ", 0                                         ; one result
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Works like a NAND gate.
;
; @details The result is 0 only if both inputs are 1.
;
; @param   eax  first bit
; @param   ecx  second bit
; @retval  eax  result
;
Nand:
.Nand_Start:
  and       eax, ecx                                            ; 1 only if both are 1
  xor       eax, 1                                              ; turn it around
  ret                                                           ; return to caller

;
; @brief   Shows one result.
;
; @details None
;
; @param   eax  bit
; @retval  None
;
Show:
.Show_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       esi, eax                                            ; load the bit
  lea       rdi, [Text_Bit]                                     ; load address of the text
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.Show_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Shows the results of four gates for all inputs.
;
; @details ebx is input a, r12d is input b, r13d is the result of the first gate.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  lea       rdi, [Text_Title]                                   ; load address of the names
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show them
  xor       ebx, ebx                                            ; a is 0
  xor       r12d, r12d                                          ; b is 0
.main_Inputs:
  lea       rdi, [Text_Inputs]                                  ; load address of the text
  mov       esi, ebx                                            ; load a
  mov       edx, r12d                                           ; load b
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show both
.main_Nand:
  mov       eax, ebx                                            ; load a
  mov       ecx, r12d                                           ; load b
  call      Nand                                                ; one gate
  mov       r13d, eax                                           ; keep the result
  call      Show                                                ; show it
.main_And:
  mov       eax, r13d                                           ; load the result of NAND
  mov       ecx, r13d                                           ; load it again
  call      Nand                                                ; a second gate turns it around
  call      Show                                                ; show it
.main_Or:
  mov       eax, ebx                                            ; load a
  mov       ecx, ebx                                            ; load a again
  call      Nand                                                ; turn a around
  mov       edx, eax                                            ; keep it
  mov       eax, r12d                                           ; load b
  mov       ecx, r12d                                           ; load b again
  call      Nand                                                ; turn b around
  mov       ecx, edx                                            ; load the turned a
  call      Nand                                                ; the third gate makes OR
  call      Show                                                ; show it
.main_Xor:
  mov       eax, ebx                                            ; load a
  mov       ecx, r13d                                           ; load the result of NAND
  call      Nand                                                ; second gate
  mov       edx, eax                                            ; keep it
  mov       eax, r12d                                           ; load b
  mov       ecx, r13d                                           ; load the result of NAND
  call      Nand                                                ; third gate
  mov       ecx, edx                                            ; load the second result
  call      Nand                                                ; the fourth gate makes XOR
  call      Show                                                ; show it
.main_Next:
  lea       rdi, [Text_End]                                     ; load address of the new line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  xor       r12d, 1                                             ; change b
  jnz       .main_Inputs                                        ; repeat if b is 1 now
  xor       ebx, 1                                              ; change a
  jnz       .main_Inputs                                        ; repeat if a is 1 now
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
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
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text_Title:`                                             | A name for the memory that follows. In the code, `Text_Title` is the address of its first byte, and `[Text_Title]` is what lies there. |
| 24       | `db "a b nand and or xor", 10, 0`                         | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 25       | `Text_Inputs:`                                            | A name for the memory that follows. In the code, `Text_Inputs` is the address of its first byte, and `[Text_Inputs]` is what lies there. |
| 26       | `db "%d %d ", 0`                                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 27       | `Text_Bit:`                                               | A name for the memory that follows. In the code, `Text_Bit` is the address of its first byte, and `[Text_Bit]` is what lies there. |
| 28       | `db "%d ", 0`                                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 29       | `Text_End:`                                               | A name for the memory that follows. In the code, `Text_End` is the address of its first byte, and `[Text_End]` is what lies there. |
| 30       | `db 10, 0`                                                | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 36       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `Nand:`                                                   | The function `Nand` begins here. What it does: Works like a NAND gate. |
| 48       | `.Nand_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Nand_Start`. |
| 49       | `and eax, ecx`                                            | It keeps the bits of `eax` where the number in `ecx` also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 50       | `xor eax, 1`                                              | It turns every bit of `eax` around where the number 1 has a 1, and leaves the others alone. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 51       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 61       | `Show:`                                                   | The function `Show` begins here. What it does: Shows one result. |
| 62       | `.Show_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Push_Registers`. |
| 63       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 64       | `mov esi, eax`                                            | It copies the number in `eax` into `esi`. `eax` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 65       | `lea rdi, [Text_Bit]`                                     | It works out the address of `Text_Bit` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 67       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `.Show_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pop_Registers`. |
| 69       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 70       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 80       | `main:`                                                   | The function `main` begins here. What it does: Shows the results of four gates for all inputs. |
| 81       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 82       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 83       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 84       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 85       | `lea rdi, [Text_Title]`                                   | It works out the address of `Text_Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 86       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 87       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 88       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 89       | `xor r12d, r12d`                                          | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 90       | `.main_Inputs:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Inputs`. |
| 91       | `lea rdi, [Text_Inputs]`                                  | It works out the address of `Text_Inputs` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 92       | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 93       | `mov edx, r12d`                                           | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 94       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 95       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 96       | `.main_Nand:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Nand`. |
| 97       | `mov eax, ebx`                                            | It copies the number in `ebx` into `eax`. `ebx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 98       | `mov ecx, r12d`                                           | It copies the number in `r12d` into `ecx`. `r12d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 99       | `call Nand`                                               | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 100      | `mov r13d, eax`                                           | It copies the number in `eax` into `r13d`. `eax` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 101      | `call Show`                                               | It calls the function `Show`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show`. When `Show` is done, its `ret` comes back to the next line. What `Show` does: Shows one result. |
| 102      | `.main_And:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_And`. |
| 103      | `mov eax, r13d`                                           | It copies the number in `r13d` into `eax`. `r13d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 104      | `mov ecx, r13d`                                           | It copies the number in `r13d` into `ecx`. `r13d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 105      | `call Nand`                                               | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 106      | `call Show`                                               | It calls the function `Show`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show`. When `Show` is done, its `ret` comes back to the next line. What `Show` does: Shows one result. |
| 107      | `.main_Or:`                                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Or`. |
| 108      | `mov eax, ebx`                                            | It copies the number in `ebx` into `eax`. `ebx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 109      | `mov ecx, ebx`                                            | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 110      | `call Nand`                                               | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 111      | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 112      | `mov eax, r12d`                                           | It copies the number in `r12d` into `eax`. `r12d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 113      | `mov ecx, r12d`                                           | It copies the number in `r12d` into `ecx`. `r12d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 114      | `call Nand`                                               | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 115      | `mov ecx, edx`                                            | It copies the number in `edx` into `ecx`. `edx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 116      | `call Nand`                                               | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 117      | `call Show`                                               | It calls the function `Show`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show`. When `Show` is done, its `ret` comes back to the next line. What `Show` does: Shows one result. |
| 118      | `.main_Xor:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Xor`. |
| 119      | `mov eax, ebx`                                            | It copies the number in `ebx` into `eax`. `ebx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 120      | `mov ecx, r13d`                                           | It copies the number in `r13d` into `ecx`. `r13d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 121      | `call Nand`                                               | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 122      | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 123      | `mov eax, r12d`                                           | It copies the number in `r12d` into `eax`. `r12d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 124      | `mov ecx, r13d`                                           | It copies the number in `r13d` into `ecx`. `r13d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 125      | `call Nand`                                               | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 126      | `mov ecx, edx`                                            | It copies the number in `edx` into `ecx`. `edx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 127      | `call Nand`                                               | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 128      | `call Show`                                               | It calls the function `Show`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show`. When `Show` is done, its `ret` comes back to the next line. What `Show` does: Shows one result. |
| 129      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 130      | `lea rdi, [Text_End]`                                     | It works out the address of `Text_End` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 131      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 132      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 133      | `xor r12d, 1`                                             | It turns every bit of `r12d` around where the number 1 has a 1, and leaves the others alone. Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 134      | `jnz .main_Inputs`                                        | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Inputs`. If no, it simply goes on with the next line. |
| 135      | `xor ebx, 1`                                              | It turns every bit of `ebx` around where the number 1 has a 1, and leaves the others alone. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 136      | `jnz .main_Inputs`                                        | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Inputs`. If no, it simply goes on with the next line. |
| 137      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 138      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 139      | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 140      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 141      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 142      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 148      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `gates` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK005
$ nasm -f elf64 gates.asm
$ gcc gates.o -o gates
$ gdb -q ./gates
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555515f in main ()
(gdb) x/i $rip
=> 0x55555555515f <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 5 gates
```

#### Step 1 of 381, line 82: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555515f <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555160     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555515f` and is now `0x555555555160`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 381, line 83: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555160 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555162     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515f    0x00007fffffffea20
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeae8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `e8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeae8`.

#### Step 3 of 381, line 84: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555162 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555164     <main+5>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555162` and is now `0x555555555164`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 381, line 85: `lea rdi, [Text_Title]`

*load address of the names*

```text
(gdb) x/i $rip
=> 0x555555555164 <main+5>:    lea    rdi,[rip+0x2ea5]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516b     <main+12>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555164` and is now `0x55555555516b`. The instruction is 7 bytes long (`48 8d 3d a5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 381, line 86: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516b <main+12>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516d     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x55555555516b` and is now `0x55555555516d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 381, line 87: `call printf wrt ..plt`

*show them*

```text
(gdb) x/i $rip
=> 0x55555555516d <main+14>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x19               25                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555172     <main+19>           gs_base 0x0                0
* r8  0x19               25                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 25 (in hex `0x19`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x19`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffeaf8` and is now `0x0`. `rsi` was `0x7fffffffeae8` and is now `0x7fffffffe7f0`. `rdi` was `0x555555558010` and is now `0x7fffffffe7c0`. `r8` was `0x7ffff7e12680` and is now `0x19`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555516d` and is now `0x555555555172`. The instruction is 5 bytes long (`e8 be fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 381, line 88: `xor ebx, ebx`

*a is 0*

```text
(gdb) x/i $rip
=> 0x555555555172 <main+19>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555174     <main+21>           gs_base 0x0                0
  r8  0x19               25                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555172` and is now `0x555555555174`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 381, line 89: `xor r12d, r12d`

*b is 0*

```text
(gdb) x/i $rip
=> 0x555555555174 <main+21>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555177     <main.main_Inputs>   gs_base 0x0                0
  r8  0x19               25                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `0xffffeae8` (with a sign that is -5400).
- **Registers:**  `r12` was `0x7fffffffeae8` and is now `0x0`. `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 381, line 91: `lea rdi, [Text_Inputs]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Inputs>:    lea    rdi,[rip+0x2eac]        # 0x55555555802a
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517e     <main.main_Inputs+7>   gs_base 0x0                0
  r8  0x19               25                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555802a` goes into `rdi`. This is the address of `Text_Inputs`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x55555555802a`. `rip` was `0x555555555177` and is now `0x55555555517e`. The instruction is 7 bytes long (`48 8d 3d ac 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 381, line 92: `mov esi, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Inputs+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555180     <main.main_Inputs+9>   gs_base 0x0                0
  r8  0x19               25                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `0`. Before, `esi` held `0xffffe7f0` (with a sign that is -6160). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f0` and is now `0x0`. `rip` was `0x55555555517e` and is now `0x555555555180`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 381, line 93: `mov edx, r12d`

*load b*

```text
(gdb) x/i $rip
=> 0x555555555180 <main.main_Inputs+9>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555183     <main.main_Inputs+1…   gs_base 0x0                0
  r8  0x19               25                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555180` and is now `0x555555555183`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 381, line 94: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555183 <main.main_Inputs+12>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555185     <main.main_Inputs+1…   gs_base 0x0                0
  r8  0x19               25                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 25 (in hex `0x19`).
- **Registers:**  `rax` was `0x19` and is now `0x0`. `rip` was `0x555555555183` and is now `0x555555555185`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 381, line 95: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Inputs+14>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555518a
(gdb) continue
(gdb) info registers
* rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518a     <main.main_Nand>    gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x6`. `rsi` was `0x0` and is now `0x7fffffffe7f1`. `rdi` was `0x55555555802a` and is now `0x7fffffffe7c0`. `r8` was `0x19` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555185` and is now `0x55555555518a`. The instruction is 5 bytes long (`e8 a6 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 381, line 97: `mov eax, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Nand>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518c     <main.main_Nand+2>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. Before, `eax` held `6`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x6` and is now `0x0`. `rip` was `0x55555555518a` and is now `0x55555555518c`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 381, line 98: `mov ecx, r12d`

*load b*

```text
(gdb) x/i $rip
=> 0x55555555518c <main.main_Nand+2>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518f     <main.main_Nand+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555518c` and is now `0x55555555518f`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 381, line 99: `call Nand`

*one gate*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Nand+5>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555194    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555194`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x55555555518f` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `94 51 55 55 55 55 00 00`. As a number that is `0x555555555194`.

#### Step 17 of 381, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555194    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 381, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555194    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 381, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555194     <main.main_Nand+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555194`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555145` and is now `0x555555555194`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `94 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 20 of 381, line 100: `mov r13d, eax`

*keep the result*

```text
(gdb) x/i $rip
=> 0x555555555194 <main.main_Nand+10>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555197     <main.main_Nand+13>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555194` and is now `0x555555555197`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 381, line 101: `call Show`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555197 <main.main_Nand+13>:    call   0x555555555146 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555146     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x000055555555519c    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555519c`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555197` and is now `0x555555555146`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `9c 51 55 55 55 55 00 00`. As a number that is `0x55555555519c`.

#### Step 22 of 381, line 63: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555146 <Show.Show_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514a     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x000055555555519c
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe998`. The processor calculates 0x7fffffffe998 − 8 = 0x7fffffffe990 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555146` and is now `0x55555555514a`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 23 of 381, line 64: `mov esi, eax`

*load the bit*

```text
(gdb) x/i $rip
=> 0x55555555514a <Show.Show_Push_Registers+4>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514c     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x000055555555519c
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `1`. Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0x1`. `rip` was `0x55555555514a` and is now `0x55555555514c`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 381, line 65: `lea rdi, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x55555555514c <Show.Show_Push_Registers+6>:    lea    rdi,[rip+0x2ee0]        # 0x555555558033
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558033     93824992247859         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555153     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x000055555555519c
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558033` goes into `rdi`. This is the address of `Text_Bit`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558033`. `rip` was `0x55555555514c` and is now `0x555555555153`. The instruction is 7 bytes long (`48 8d 3d e0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 381, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555153 <Show.Show_Push_Registers+13>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558033     93824992247859         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555155     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x000055555555519c
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 381, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555155 <Show.Show_Push_Registers+15>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x55555555515a
(gdb) continue
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515a     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x000055555555519c
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rsi` was `0x1` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558033` and is now `0x7fffffffe7b0`. `rip` was `0x555555555155` and is now `0x55555555515a`. The instruction is 5 bytes long (`e8 d6 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 381, line 69: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555515a <Show.Show_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555515e     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x000055555555519c    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe990`. The processor calculates 0x7fffffffe990 + 8 = 0x7fffffffe998 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `rip` was `0x55555555515a` and is now `0x55555555515e`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 381, line 70: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555515e <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519c     <main.main_And>     gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555519c`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x55555555515e` and is now `0x55555555519c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `9c 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 29 of 381, line 103: `mov eax, r13d`

*load the result of NAND*

```text
(gdb) x/i $rip
=> 0x55555555519c <main.main_And>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519f     <main.main_And+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is `1`. Before, `eax` held `5`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5` and is now `0x1`. `rip` was `0x55555555519c` and is now `0x55555555519f`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 381, line 104: `mov ecx, r13d`

*load it again*

```text
(gdb) x/i $rip
=> 0x55555555519f <main.main_And+3>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a2     <main.main_And+6>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x55555555519f` and is now `0x5555555551a2`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 381, line 105: `call Nand`

*a second gate turns it around*

```text
(gdb) x/i $rip
=> 0x5555555551a2 <main.main_And+6>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551a7    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551a7`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551a2` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `a7 51 55 55 55 55 00 00`. As a number that is `0x5555555551a7`.

#### Step 32 of 381, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551a7    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 381, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551a7    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 381, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a7     <main.main_And+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551a7`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555145` and is now `0x5555555551a7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `a7 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 35 of 381, line 106: `call Show`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551a7 <main.main_And+11>:    call   0x555555555146 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555146     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551ac    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ac`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551a7` and is now `0x555555555146`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `ac 51 55 55 55 55 00 00`. As a number that is `0x5555555551ac`.

#### Step 36 of 381, line 63: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555146 <Show.Show_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514a     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ac
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe998`. The processor calculates 0x7fffffffe998 − 8 = 0x7fffffffe990 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555146` and is now `0x55555555514a`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 37 of 381, line 64: `mov esi, eax`

*load the bit*

```text
(gdb) x/i $rip
=> 0x55555555514a <Show.Show_Push_Registers+4>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514c     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ac
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `0`. Before, `esi` held `0xffffe7e1` (with a sign that is -6175). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0x0`. `rip` was `0x55555555514a` and is now `0x55555555514c`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 381, line 65: `lea rdi, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x55555555514c <Show.Show_Push_Registers+6>:    lea    rdi,[rip+0x2ee0]        # 0x555555558033
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558033     93824992247859         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555153     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ac
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558033` goes into `rdi`. This is the address of `Text_Bit`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558033`. `rip` was `0x55555555514c` and is now `0x555555555153`. The instruction is 7 bytes long (`48 8d 3d e0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 381, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555153 <Show.Show_Push_Registers+13>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558033     93824992247859         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555155     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ac
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 381, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555155 <Show.Show_Push_Registers+15>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x55555555515a
(gdb) continue
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515a     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ac
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558033` and is now `0x7fffffffe7b0`. `rip` was `0x555555555155` and is now `0x55555555515a`. The instruction is 5 bytes long (`e8 d6 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 381, line 69: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555515a <Show.Show_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555515e     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551ac    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe990`. The processor calculates 0x7fffffffe990 + 8 = 0x7fffffffe998 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `rip` was `0x55555555515a` and is now `0x55555555515e`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 42 of 381, line 70: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555515e <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551ac     <main.main_Or>      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ac`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x55555555515e` and is now `0x5555555551ac`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `ac 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 43 of 381, line 108: `mov eax, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x5555555551ac <main.main_Or>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551ae     <main.main_Or+2>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. Before, `eax` held `5`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5` and is now `0x0`. `rip` was `0x5555555551ac` and is now `0x5555555551ae`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 381, line 109: `mov ecx, ebx`

*load a again*

```text
(gdb) x/i $rip
=> 0x5555555551ae <main.main_Or+2>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551b0     <main.main_Or+4>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x5555555551ae` and is now `0x5555555551b0`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 381, line 110: `call Nand`

*turn a around*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <main.main_Or+4>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551b5    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551b5`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551b0` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `b5 51 55 55 55 55 00 00`. As a number that is `0x5555555551b5`.

#### Step 46 of 381, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551b5    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 381, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551b5    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 381, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551b5     <main.main_Or+9>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551b5`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555145` and is now `0x5555555551b5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `b5 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 49 of 381, line 111: `mov edx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <main.main_Or+9>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551b7     <main.main_Or+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x5555555551b5` and is now `0x5555555551b7`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 381, line 112: `mov eax, r12d`

*load b*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <main.main_Or+11>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551ba     <main.main_Or+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `0`. Before, `eax` held `1`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x5555555551b7` and is now `0x5555555551ba`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 381, line 113: `mov ecx, r12d`

*load b again*

```text
(gdb) x/i $rip
=> 0x5555555551ba <main.main_Or+14>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551bd     <main.main_Or+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x5555555551ba` and is now `0x5555555551bd`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 381, line 114: `call Nand`

*turn b around*

```text
(gdb) x/i $rip
=> 0x5555555551bd <main.main_Or+17>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551c2    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551c2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551bd` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `c2 51 55 55 55 55 00 00`. As a number that is `0x5555555551c2`.

#### Step 53 of 381, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551c2    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 381, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551c2    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 381, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c2     <main.main_Or+22>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551c2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555145` and is now `0x5555555551c2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `c2 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 56 of 381, line 115: `mov ecx, edx`

*load the turned a*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <main.main_Or+22>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c4     <main.main_Or+24>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x5555555551c2` and is now `0x5555555551c4`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 381, line 116: `call Nand`

*the third gate makes OR*

```text
(gdb) x/i $rip
=> 0x5555555551c4 <main.main_Or+24>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551c9    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551c9`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551c4` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `c9 51 55 55 55 55 00 00`. As a number that is `0x5555555551c9`.

#### Step 58 of 381, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551c9    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 381, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551c9    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 381, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551c9     <main.main_Or+29>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555145` and is now `0x5555555551c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `c9 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 61 of 381, line 117: `call Show`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551c9 <main.main_Or+29>:    call   0x555555555146 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555146     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551ce    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ce`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x5555555551c9` and is now `0x555555555146`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `ce 51 55 55 55 55 00 00`. As a number that is `0x5555555551ce`.

#### Step 62 of 381, line 63: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555146 <Show.Show_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514a     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ce
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe998`. The processor calculates 0x7fffffffe998 − 8 = 0x7fffffffe990 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555146` and is now `0x55555555514a`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 63 of 381, line 64: `mov esi, eax`

*load the bit*

```text
(gdb) x/i $rip
=> 0x55555555514a <Show.Show_Push_Registers+4>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514c     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ce
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `0`. Before, `esi` held `0xffffe7e1` (with a sign that is -6175). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0x0`. `rip` was `0x55555555514a` and is now `0x55555555514c`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 381, line 65: `lea rdi, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x55555555514c <Show.Show_Push_Registers+6>:    lea    rdi,[rip+0x2ee0]        # 0x555555558033
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558033     93824992247859         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555153     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ce
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558033` goes into `rdi`. This is the address of `Text_Bit`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558033`. `rip` was `0x55555555514c` and is now `0x555555555153`. The instruction is 7 bytes long (`48 8d 3d e0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 381, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555153 <Show.Show_Push_Registers+13>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558033     93824992247859         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555155     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ce
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 381, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555155 <Show.Show_Push_Registers+15>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 5 at 0x55555555515a
(gdb) continue
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515a     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea60    0x00005555555551ce
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x1` and is now `0x0`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558033` and is now `0x7fffffffe7b0`. `rip` was `0x555555555155` and is now `0x55555555515a`. The instruction is 5 bytes long (`e8 d6 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 381, line 69: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555515a <Show.Show_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555515e     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00005555555551ce    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe990`. The processor calculates 0x7fffffffe990 + 8 = 0x7fffffffe998 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `rip` was `0x55555555515a` and is now `0x55555555515e`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 68 of 381, line 70: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555515e <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551ce     <main.main_Xor>     gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ce`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x55555555515e` and is now `0x5555555551ce`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `ce 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 69 of 381, line 119: `mov eax, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main.main_Xor>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d0     <main.main_Xor+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. Before, `eax` held `5`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5` and is now `0x0`. `rip` was `0x5555555551ce` and is now `0x5555555551d0`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 381, line 120: `mov ecx, r13d`

*load the result of NAND*

```text
(gdb) x/i $rip
=> 0x5555555551d0 <main.main_Xor+2>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d3     <main.main_Xor+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515f
(gdb) x/44xb 0x555555558010
0x555555558010:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x555555558018:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x555555558020:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x555555558028:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x555555558038:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x5555555551d0` and is now `0x5555555551d3`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 70 of the 381 steps of `gates`.** You find all of them in the extra book [05-gates.pdf](../textbook/steps/05-gates.pdf).

The other steps follow in [Week 6a](../WEEK006/WEEK006a.md).

---

[Back to Week 5](WEEK005.md)
