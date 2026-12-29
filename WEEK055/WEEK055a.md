# Week 55a: Every Line and Every Step in GDB

This is the second notebook of [Week 55](WEEK055.md), *Linked Lists: Data That Points to Data*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `chain.asm`: the source code

```nasm
;
; FILE: chain.asm
;
; DESCRIPTION:
; A chain of numbers on the heap.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

struc Node                                                      ; one part of the chain
.next:
  resq      1                                                   ; address of the next one, or 0
.number:
  resd      1                                                   ; what it holds
  alignb    8                                                   ; 4 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
First:
  dq        0                                                   ; address of the first node, or 0
Form:
  db        "%d ", 0                                            ; one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a number in front of the chain.
;
; @details Nothing has to be moved. Only two addresses change.
;
; @param   edi  the number
; @retval  None
;
Add_Front:
.Add_Front_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       ebx, edi                                            ; keep the number
  mov       edi, Node_size                                      ; load the size of one node
  call      malloc wrt ..plt                                    ; ask for a room
  mov       [rax+Node.number], ebx                              ; store the number
  mov       r10, [First]                                        ; load address of the old first one
  mov       [rax+Node.next], r10                                ; it comes behind the new one
  mov       [First], rax                                        ; the new one is the first now
.Add_Front_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows all numbers of the chain.
;
; @details It follows the addresses until one is 0.
;
; @param   None
; @retval  None
;
Show_Chain:
.Show_Chain_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       rbx, [First]                                        ; begin with the first node
.Show_Chain_Next:
  cmp       rbx, 0                                              ; is this the end?
  je        .Show_Chain_Done                                    ; yes, stop
  lea       rdi, [Form]                                         ; load address of the line
  mov       esi, [rbx+Node.number]                              ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  mov       rbx, [rbx+Node.next]                                ; go to the next node
  jmp       .Show_Chain_Next                                    ; repeat
.Show_Chain_Done:
  mov       edi, 10                                             ; load the letter
  call      putchar wrt ..plt                                   ; end the line
.Show_Chain_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Takes a number out of the chain.
;
; @details r12 is the address of the place that points at the node.
;
; @param   edi  the number
; @retval  None
;
Remove:
.Remove_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       r12, [First]                                        ; begin with the first address
.Remove_Look:
  mov       rbx, [r12]                                          ; load address of the node
  cmp       rbx, 0                                              ; is this the end?
  je        .Remove_Pop_Registers                               ; yes, the number is not here
  cmp       [rbx+Node.number], edi                              ; is it the right one?
  je        .Remove_Cut                                         ; yes, take it out
  lea       r12, [rbx+Node.next]                                ; go to the next address
  jmp       .Remove_Look                                        ; look again
.Remove_Cut:
  mov       rax, [rbx+Node.next]                                ; load what comes behind it
  mov       [r12], rax                                          ; the chain goes on there
  mov       rdi, rbx                                            ; load address of the node
  call      free wrt ..plt                                      ; give its room back
.Remove_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Builds a chain and takes one number out.
;
; @details The last number that comes in is the first one in the chain.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, 10                                             ; load the number
  call      Add_Front                                           ; put it in front
  mov       edi, 20                                             ; load the number
  call      Add_Front                                           ; put it in front
  mov       edi, 30                                             ; load the number
  call      Add_Front                                           ; put it in front
  mov       edi, 40                                             ; load the number
  call      Add_Front                                           ; put it in front
  call      Show_Chain                                          ; show the chain
  mov       edi, 20                                             ; load the number
  call      Remove                                              ; take it out
  call      Show_Chain                                          ; show it again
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
| 14       | `extern free`                                             | `free` is not in this file. The linker finds it in a library. |
| 15       | `extern malloc`                                           | `malloc` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 17       | `extern putchar`                                          | `putchar` is not in this file. The linker finds it in a library. |
| 19       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `struc Node`                                              | It begins the plan of a thing with several fields, called `Node`. It makes no bytes. NASM only counts the distances of the fields. |
| 22       | `.next:`                                                  | A name for this place inside the data.                       |
| 23       | `resq 1`                                                  | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 24       | `.number:`                                                | A name for this place inside the data.                       |
| 25       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 26       | `alignb 8`                                                | It leaves bytes empty until the address is divisible by 8.   |
| 27       | `endstruc`                                                | The plan ends here. NASM now also knows `Node_size`, the number of bytes of one whole thing. |
| 33       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 34       | `First:`                                                  | A name for the memory that follows. In the code, `First` is the address of its first byte, and `[First]` is what lies there. |
| 35       | `dq 0`                                                    | It writes a number into memory. `dq` means 8 bytes for each number. |
| 36       | `Form:`                                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 37       | `db "%d ", 0`                                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 43       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 53       | `Add_Front:`                                              | The function `Add_Front` begins here. What it does: Puts a number in front of the chain. |
| 54       | `.Add_Front_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Front_Push_Registers`. |
| 55       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 56       | `mov ebx, edi`                                            | It copies the number in `edi` into `ebx`. `edi` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 57       | `mov edi, Node_size`                                      | It puts the number `Node_size` (the bytes of one whole `Node`) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 58       | `call malloc wrt ..plt`                                   | It calls the function `malloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `malloc`. When `malloc` is done, its `ret` comes back to the next line. What `malloc` does: gives room on the heap. The words `wrt ..plt` let the linker find it in a library. |
| 59       | `mov [rax+Node.number], ebx`                              | It copies the number in `ebx` into the memory at the address in `rax` plus the distance of the field `Node.number` (4 bytes). The old number there is gone. No flag changes. |
| 60       | `mov r10, [First]`                                        | It goes to the memory at the place that is called `First`, reads 8 bytes and copies them into `r10`. The memory keeps its number. The old number in `r10` is gone. No flag changes. |
| 61       | `mov [rax+Node.next], r10`                                | It copies the number in `r10` into the memory at the address in `rax` plus the distance of the field `Node.next` (8 bytes). The old number there is gone. No flag changes. |
| 62       | `mov [First], rax`                                        | It copies the number in `rax` into the memory at the place that is called `First` (8 bytes). The old number there is gone. No flag changes. |
| 63       | `.Add_Front_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Front_Pop_Registers`. |
| 64       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 65       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 75       | `Show_Chain:`                                             | The function `Show_Chain` begins here. What it does: Shows all numbers of the chain. |
| 76       | `.Show_Chain_Push_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Chain_Push_Registers`. |
| 77       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 78       | `mov rbx, [First]`                                        | It goes to the memory at the place that is called `First`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 79       | `.Show_Chain_Next:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Chain_Next`. |
| 80       | `cmp rbx, 0`                                              | It compares the number in `rbx` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 81       | `je .Show_Chain_Done`                                     | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Show_Chain_Done`. If no, it simply goes on with the next line. |
| 82       | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 83       | `mov esi, [rbx+Node.number]`                              | It goes to the memory at the address in `rbx` plus the distance of the field `Node.number`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 84       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 85       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 86       | `mov rbx, [rbx+Node.next]`                                | It goes to the memory at the address in `rbx` plus the distance of the field `Node.next`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 87       | `jmp .Show_Chain_Next`                                    | It jumps to `.Show_Chain_Next`, always, without a question. The program goes on there. No flag changes. |
| 88       | `.Show_Chain_Done:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Chain_Done`. |
| 89       | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 90       | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 91       | `.Show_Chain_Pop_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Chain_Pop_Registers`. |
| 92       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 93       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 103      | `Remove:`                                                 | The function `Remove` begins here. What it does: Takes a number out of the chain. |
| 104      | `.Remove_Push_Registers:`                                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Remove_Push_Registers`. |
| 105      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 106      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 107      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 108      | `lea r12, [First]`                                        | It works out the address of `First` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 109      | `.Remove_Look:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Remove_Look`. |
| 110      | `mov rbx, [r12]`                                          | It goes to the memory at the address in `r12`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 111      | `cmp rbx, 0`                                              | It compares the number in `rbx` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 112      | `je .Remove_Pop_Registers`                                | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Remove_Pop_Registers`. If no, it simply goes on with the next line. |
| 113      | `cmp [rbx+Node.number], edi`                              | It compares the number in memory at the address in `rbx` plus the distance of the field `Node.number` (4 bytes) with the number in `edi`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 114      | `je .Remove_Cut`                                          | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Remove_Cut`. If no, it simply goes on with the next line. |
| 115      | `lea r12, [rbx+Node.next]`                                | It works out the address in `rbx` plus the distance of the field `Node.next` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 116      | `jmp .Remove_Look`                                        | It jumps to `.Remove_Look`, always, without a question. The program goes on there. No flag changes. |
| 117      | `.Remove_Cut:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Remove_Cut`. |
| 118      | `mov rax, [rbx+Node.next]`                                | It goes to the memory at the address in `rbx` plus the distance of the field `Node.next`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 119      | `mov [r12], rax`                                          | It copies the number in `rax` into the memory at the address in `r12` (8 bytes). The old number there is gone. No flag changes. |
| 120      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 121      | `call free wrt ..plt`                                     | It calls the function `free`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `free`. When `free` is done, its `ret` comes back to the next line. What `free` does: gives room back to the heap. The words `wrt ..plt` let the linker find it in a library. |
| 122      | `.Remove_Pop_Registers:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Remove_Pop_Registers`. |
| 123      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 124      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 125      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 126      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 136      | `main:`                                                   | The function `main` begins here. What it does: Builds a chain and takes one number out. |
| 137      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 138      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 139      | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 140      | `call Add_Front`                                          | It calls the function `Add_Front`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Front`. When `Add_Front` is done, its `ret` comes back to the next line. What `Add_Front` does: Puts a number in front of the chain. |
| 141      | `mov edi, 20`                                             | It puts the number 20 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 142      | `call Add_Front`                                          | It calls the function `Add_Front`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Front`. When `Add_Front` is done, its `ret` comes back to the next line. What `Add_Front` does: Puts a number in front of the chain. |
| 143      | `mov edi, 30`                                             | It puts the number 30 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 144      | `call Add_Front`                                          | It calls the function `Add_Front`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Front`. When `Add_Front` is done, its `ret` comes back to the next line. What `Add_Front` does: Puts a number in front of the chain. |
| 145      | `mov edi, 40`                                             | It puts the number 40 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 146      | `call Add_Front`                                          | It calls the function `Add_Front`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Front`. When `Add_Front` is done, its `ret` comes back to the next line. What `Add_Front` does: Puts a number in front of the chain. |
| 147      | `call Show_Chain`                                         | It calls the function `Show_Chain`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Chain`. When `Show_Chain` is done, its `ret` comes back to the next line. What `Show_Chain` does: Shows all numbers of the chain. |
| 148      | `mov edi, 20`                                             | It puts the number 20 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 149      | `call Remove`                                             | It calls the function `Remove`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Remove`. When `Remove` is done, its `ret` comes back to the next line. What `Remove` does: Takes a number out of the chain. |
| 150      | `call Show_Chain`                                         | It calls the function `Show_Chain`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Chain`. When `Show_Chain` is done, its `ret` comes back to the next line. What `Show_Chain` does: Shows all numbers of the chain. |
| 151      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 152      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 153      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 154      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 160      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `chain` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK055
$ nasm -f elf64 chain.asm
$ gcc chain.o -o chain
$ gdb -q ./chain
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00005555555551fc in main ()
(gdb) x/i $rip
=> 0x5555555551fc <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 55 chain
```

#### Step 1 of 159, line 138: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551fc <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555200     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/12xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 − 8 = 0x7fffffffe9c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551fc` and is now `0x555555555200`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 159, line 139: `mov edi, 10`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555200 <main+4>:    mov    edi,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555205     <main+9>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/12xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0xa`. `rip` was `0x555555555200` and is now `0x555555555205`. The instruction is 5 bytes long (`bf 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 159, line 140: `call Add_Front`

*put it in front*

```text
(gdb) x/i $rip
=> 0x555555555205 <main+9>:    call   0x555555555170 <Add_Front.Add_Front_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555170     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555520a    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551fc    0x00007fffffffea30
(gdb) x/12xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555520a`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Front`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555205` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `0a 52 55 55 55 55 00 00`. As a number that is `0x55555555520a`.

#### Step 4 of 159, line 55: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Front.Add_Front_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555171     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555520a
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555170` and is now `0x555555555171`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 5 of 159, line 56: `mov ebx, edi`

*keep the number*

```text
(gdb) x/i $rip
=> 0x555555555171 <Add_Front.Add_Front_Push_Registers+1>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555520a
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is 10 (in hex `0xa`). Before, `ebx` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0xa`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 159, line 57: `mov edi, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x555555555173 <Add_Front.Add_Front_Push_Registers+3>:    mov    edi,0x10
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x10               16                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555178     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555520a
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `edi`. That fills 4 bytes. Before, `edi` held 10 (in hex `0xa`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0xa` and is now `0x10`. `rip` was `0x555555555173` and is now `0x555555555178`. The instruction is 5 bytes long (`bf 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 159, line 58: `call malloc wrt ..plt`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Front.Add_Front_Push_Registers+8>:    call   0x555555555060 <malloc@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559010     93824992251920       * r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0xa                10                   * r10 0x20               32                     ss     0x2b               43
* rcx 0x21               33                   * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517d     <Add_Front.Add_Fron…   gs_base 0x0                0
* r8  0x55555557a000     93824992387072       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555520a
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `malloc wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559010`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555559010`. `rcx` was `0x555555557da8` and is now `0x21`. `rdx` was `0x7fffffffeb08` and is now `0x0`. `rsi` was `0x7fffffffeaf8` and is now `0x0`. `rdi` was `0x10` and is now `0x555555559010`. `r8` was `0x7ffff7e12680` and is now `0x55555557a000`. `r9` was `0x7ffff7e13fa0` and is now `0x7ffff7e12ac8`. `r10` was `0x0` and is now `0x20`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555178` and is now `0x55555555517d`. The instruction is 5 bytes long (`e8 e3 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 159, line 59: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x55555555517d <Add_Front.Add_Front_Push_Registers+13>:    mov    DWORD PTR [rax+0x8],ebx
(gdb) x/4xb 0x555555559018
0x555555559018:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0xa                10                     r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555180     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555520a
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/4xb 0x555555559018
0x555555559018:    0x0a    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559010`. It calculates `rax+0x8` and gets `0x555555559018`. That is the place that we call `Form+4096`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 10 (in hex `0xa`). Before, the memory at `[rax+Node.number]` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555180`. The instruction is 3 bytes long (`89 58 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559018` (`Form+4096`) were `00 00 00 00` and are now `0a 00 00 00`. The lowest byte stands first. As a number that is 10 (in hex `0xa`).

#### Step 9 of 159, line 60: `mov r10, [First]`

*load address of the old first one*

```text
(gdb) x/i $rip
=> 0x555555555180 <Add_Front.Add_Front_Push_Registers+16>:    mov    r10,QWORD PTR [rip+0x2e89]        # 0x555555558010
(gdb) x/8xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0xa                10                   * r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555187     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555520a
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `First`. It copies 8 bytes from the memory at `[First]` into `r10`. The number is `0`. Before, `r10` held 32 (in hex `0x20`). That old number is gone now. The memory at `[First]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x20` and is now `0x0`. `rip` was `0x555555555180` and is now `0x555555555187`. The instruction is 7 bytes long (`4c 8b 15 89 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`First`): `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 10 of 159, line 61: `mov [rax+Node.next], r10`

*it comes behind the new one*

```text
(gdb) x/i $rip
=> 0x555555555187 <Add_Front.Add_Front_Push_Registers+23>:    mov    QWORD PTR [rax],r10
(gdb) x/8xb 0x555555559010
0x555555559010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518a     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555520a
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555559010
0x555555559010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559010`. That is the address: `0x555555559010`. That is the place that we call `Form+4088`. It copies 8 bytes from `r10` into the memory at `[rax+Node.next]`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555187` and is now `0x55555555518a`. The instruction is 3 bytes long (`4c 89 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555559010` (`Form+4088`): `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 11 of 159, line 62: `mov [First], rax`

*the new one is the first now*

```text
(gdb) x/i $rip
=> 0x55555555518a <Add_Front.Add_Front_Push_Registers+26>:    mov    QWORD PTR [rip+0x2e7f],rax        # 0x555555558010
(gdb) x/8xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555191     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555520a
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `First`. It copies 8 bytes from `rax` into the memory at `[First]`. The number is `0x555555559010`. Before, the memory at `[First]` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555518a` and is now `0x555555555191`. The instruction is 7 bytes long (`48 89 05 7f 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`First`) were `00 00 00 00 00 00 00 00` and are now `10 90 55 55 55 55 00 00`. The lowest byte stands first. As a number that is `0x555555559010`.

#### Step 12 of 159, line 64: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555191 <Add_Front.Add_Front_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555192     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555520a    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551fc    0x00007fffffffea30
(gdb) x/12xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0xa` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555191` and is now `0x555555555192`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 13 of 159, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555192 <Add_Front.Add_Front_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555520a     <main+14>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/12xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555520a`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555192` and is now `0x55555555520a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `0a 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 14 of 159, line 141: `mov edi, 20`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555520a <main+14>:    mov    edi,0x14
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555520f     <main+19>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/12xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 20 (in hex `0x14`) into `edi`. That fills 4 bytes. Before, `edi` held `0x55559010`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555559010` and is now `0x14`. `rip` was `0x55555555520a` and is now `0x55555555520f`. The instruction is 5 bytes long (`bf 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 159, line 142: `call Add_Front`

*put it in front*

```text
(gdb) x/i $rip
=> 0x55555555520f <main+19>:    call   0x555555555170 <Add_Front.Add_Front_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555170     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555214    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551fc    0x00007fffffffea30
(gdb) x/12xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555214`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Front`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555520f` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `14 52 55 55 55 55 00 00`. As a number that is `0x555555555214`.

#### Step 16 of 159, line 55: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Front.Add_Front_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555171     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555214
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555170` and is now `0x555555555171`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 17 of 159, line 56: `mov ebx, edi`

*keep the number*

```text
(gdb) x/i $rip
=> 0x555555555171 <Add_Front.Add_Front_Push_Registers+1>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x14               20                     r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555214
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is 20 (in hex `0x14`). Before, `ebx` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x14`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 159, line 57: `mov edi, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x555555555173 <Add_Front.Add_Front_Push_Registers+3>:    mov    edi,0x10
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x10               16                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555178     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555214
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `edi`. That fills 4 bytes. Before, `edi` held 20 (in hex `0x14`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x14` and is now `0x10`. `rip` was `0x555555555173` and is now `0x555555555178`. The instruction is 5 bytes long (`bf 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 159, line 58: `call malloc wrt ..plt`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Front.Add_Front_Push_Registers+8>:    call   0x555555555060 <malloc@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                   * r10 0x20               32                     ss     0x2b               43
* rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517d     <Add_Front.Add_Fron…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555214
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `malloc wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559030`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555559010` and is now `0x555555559030`. `rcx` was `0x21` and is now `0x555555559040`. `rsi` was `0x0` and is now `0x7ffff7e12ae8`. `rdi` was `0x10` and is now `0x555555559020`. `r8` was `0x55555557a000` and is now `0x0`. `r10` was `0x0` and is now `0x20`. `rip` was `0x555555555178` and is now `0x55555555517d`. The instruction is 5 bytes long (`e8 e3 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 159, line 59: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x55555555517d <Add_Front.Add_Front_Push_Registers+13>:    mov    DWORD PTR [rax+0x8],ebx
(gdb) x/4xb 0x555555559038
0x555555559038:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555180     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555214
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/4xb 0x555555559038
0x555555559038:    0x14    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559030`. It calculates `rax+0x8` and gets `0x555555559038`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 20 (in hex `0x14`). Before, the memory at `[rax+Node.number]` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555180`. The instruction is 3 bytes long (`89 58 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559038` were `00 00 00 00` and are now `14 00 00 00`. The lowest byte stands first. As a number that is 20 (in hex `0x14`).

#### Step 21 of 159, line 60: `mov r10, [First]`

*load address of the old first one*

```text
(gdb) x/i $rip
=> 0x555555555180 <Add_Front.Add_Front_Push_Registers+16>:    mov    r10,QWORD PTR [rip+0x2e89]        # 0x555555558010
(gdb) x/8xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                   * r10 0x555555559010     93824992251920         ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555187     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555214
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `First`. It copies 8 bytes from the memory at `[First]` into `r10`. The number is `0x555555559010`. Before, `r10` held 32 (in hex `0x20`). That old number is gone now. The memory at `[First]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x20` and is now `0x555555559010`. `rip` was `0x555555555180` and is now `0x555555555187`. The instruction is 7 bytes long (`4c 8b 15 89 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`First`): `10 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559010`.

#### Step 22 of 159, line 61: `mov [rax+Node.next], r10`

*it comes behind the new one*

```text
(gdb) x/i $rip
=> 0x555555555187 <Add_Front.Add_Front_Push_Registers+23>:    mov    QWORD PTR [rax],r10
(gdb) x/8xb 0x555555559030
0x555555559030:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x555555559010     93824992251920         ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518a     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555214
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555559030
0x555555559030:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559030`. That is the address: `0x555555559030`. It copies 8 bytes from `r10` into the memory at `[rax+Node.next]`. The number is `0x555555559010`. Before, the memory at `[rax+Node.next]` held `0`. That old number is gone now. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555187` and is now `0x55555555518a`. The instruction is 3 bytes long (`4c 89 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559030` were `00 00 00 00 00 00 00 00` and are now `10 90 55 55 55 55 00 00`. The lowest byte stands first. As a number that is `0x555555559010`.

#### Step 23 of 159, line 62: `mov [First], rax`

*the new one is the first now*

```text
(gdb) x/i $rip
=> 0x55555555518a <Add_Front.Add_Front_Push_Registers+26>:    mov    QWORD PTR [rip+0x2e7f],rax        # 0x555555558010
(gdb) x/8xb 0x555555558010
0x555555558010:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x14               20                     r10 0x555555559010     93824992251920         ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555191     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555214
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `First`. It copies 8 bytes from `rax` into the memory at `[First]`. The number is `0x555555559030`. Before, the memory at `[First]` held `0x555555559010`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555518a` and is now `0x555555555191`. The instruction is 7 bytes long (`48 89 05 7f 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`First`) were `10 90 55 55 55 55 00 00` and are now `30 90 55 55 55 55 00 00`. The lowest byte stands first. As a number that is `0x555555559030`.

#### Step 24 of 159, line 64: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555191 <Add_Front.Add_Front_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x0                0                      r10 0x555555559010     93824992251920         ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555192     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555214    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551fc    0x00007fffffffea30
(gdb) x/12xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x14` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555191` and is now `0x555555555192`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 25 of 159, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555192 <Add_Front.Add_Front_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x555555559010     93824992251920         ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559020     93824992251936         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555214     <main+24>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/12xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555214`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555192` and is now `0x555555555214`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `14 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 26 of 159, line 143: `mov edi, 30`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555214 <main+24>:    mov    edi,0x1e
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x555555559010     93824992251920         ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555219     <main+29>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/12xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 30 (in hex `0x1e`) into `edi`. That fills 4 bytes. Before, `edi` held `0x55559020`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555559020` and is now `0x1e`. `rip` was `0x555555555214` and is now `0x555555555219`. The instruction is 5 bytes long (`bf 1e 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 159, line 144: `call Add_Front`

*put it in front*

```text
(gdb) x/i $rip
=> 0x555555555219 <main+29>:    call   0x555555555170 <Add_Front.Add_Front_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x555555559010     93824992251920         ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555170     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551fc    0x00007fffffffea30
(gdb) x/12xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555521e`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Front`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555219` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `1e 52 55 55 55 55 00 00`. As a number that is `0x55555555521e`.

#### Step 28 of 159, line 55: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Front.Add_Front_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x555555559010     93824992251920         ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555171     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555170` and is now `0x555555555171`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 29 of 159, line 56: `mov ebx, edi`

*keep the number*

```text
(gdb) x/i $rip
=> 0x555555555171 <Add_Front.Add_Front_Push_Registers+1>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x1e               30                     r10 0x555555559010     93824992251920         ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x1e               30                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is 30 (in hex `0x1e`). Before, `ebx` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x1e`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 159, line 57: `mov edi, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x555555555173 <Add_Front.Add_Front_Push_Registers+3>:    mov    edi,0x10
(gdb) stepi
(gdb) info registers
  rax 0x555555559030     93824992251952         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x555555559010     93824992251920         ss     0x2b               43
  rcx 0x555555559040     93824992251968         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x10               16                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555178     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `edi`. That fills 4 bytes. Before, `edi` held 30 (in hex `0x1e`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1e` and is now `0x10`. `rip` was `0x555555555173` and is now `0x555555555178`. The instruction is 5 bytes long (`bf 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 159, line 58: `call malloc wrt ..plt`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Front.Add_Front_Push_Registers+8>:    call   0x555555555060 <malloc@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                   * r10 0x20               32                     ss     0x2b               43
* rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517d     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `malloc wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559050`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555559030` and is now `0x555555559050`. `rcx` was `0x555555559040` and is now `0x555555559060`. `rdi` was `0x10` and is now `0x555555559040`. `r10` was `0x555555559010` and is now `0x20`. `rip` was `0x555555555178` and is now `0x55555555517d`. The instruction is 5 bytes long (`e8 e3 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 159, line 59: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x55555555517d <Add_Front.Add_Front_Push_Registers+13>:    mov    DWORD PTR [rax+0x8],ebx
(gdb) x/4xb 0x555555559058
0x555555559058:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555180     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/4xb 0x555555559058
0x555555559058:    0x1e    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559050`. It calculates `rax+0x8` and gets `0x555555559058`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 30 (in hex `0x1e`). Before, the memory at `[rax+Node.number]` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555180`. The instruction is 3 bytes long (`89 58 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559058` were `00 00 00 00` and are now `1e 00 00 00`. The lowest byte stands first. As a number that is 30 (in hex `0x1e`).

#### Step 33 of 159, line 60: `mov r10, [First]`

*load address of the old first one*

```text
(gdb) x/i $rip
=> 0x555555555180 <Add_Front.Add_Front_Push_Registers+16>:    mov    r10,QWORD PTR [rip+0x2e89]        # 0x555555558010
(gdb) x/8xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                   * r10 0x555555559030     93824992251952         ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555187     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `First`. It copies 8 bytes from the memory at `[First]` into `r10`. The number is `0x555555559030`. Before, `r10` held 32 (in hex `0x20`). That old number is gone now. The memory at `[First]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x20` and is now `0x555555559030`. `rip` was `0x555555555180` and is now `0x555555555187`. The instruction is 7 bytes long (`4c 8b 15 89 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`First`): `30 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559030`.

#### Step 34 of 159, line 61: `mov [rax+Node.next], r10`

*it comes behind the new one*

```text
(gdb) x/i $rip
=> 0x555555555187 <Add_Front.Add_Front_Push_Registers+23>:    mov    QWORD PTR [rax],r10
(gdb) x/8xb 0x555555559050
0x555555559050:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x555555559030     93824992251952         ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518a     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555559050
0x555555559050:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559050`. That is the address: `0x555555559050`. It copies 8 bytes from `r10` into the memory at `[rax+Node.next]`. The number is `0x555555559030`. Before, the memory at `[rax+Node.next]` held `0`. That old number is gone now. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555187` and is now `0x55555555518a`. The instruction is 3 bytes long (`4c 89 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559050` were `00 00 00 00 00 00 00 00` and are now `30 90 55 55 55 55 00 00`. The lowest byte stands first. As a number that is `0x555555559030`.

#### Step 35 of 159, line 62: `mov [First], rax`

*the new one is the first now*

```text
(gdb) x/i $rip
=> 0x55555555518a <Add_Front.Add_Front_Push_Registers+26>:    mov    QWORD PTR [rip+0x2e7f],rax        # 0x555555558010
(gdb) x/8xb 0x555555558010
0x555555558010:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1e               30                     r10 0x555555559030     93824992251952         ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555191     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `First`. It copies 8 bytes from `rax` into the memory at `[First]`. The number is `0x555555559050`. Before, the memory at `[First]` held `0x555555559030`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555518a` and is now `0x555555555191`. The instruction is 7 bytes long (`48 89 05 7f 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`First`) were `30 90 55 55 55 55 00 00` and are now `50 90 55 55 55 55 00 00`. The lowest byte stands first. As a number that is `0x555555559050`.

#### Step 36 of 159, line 64: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555191 <Add_Front.Add_Front_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x0                0                      r10 0x555555559030     93824992251952         ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555192     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551fc    0x00007fffffffea30
(gdb) x/12xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x1e` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555191` and is now `0x555555555192`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 37 of 159, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555192 <Add_Front.Add_Front_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x555555559030     93824992251952         ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559040     93824992251968         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555521e     <main+34>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/12xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555521e`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555192` and is now `0x55555555521e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `1e 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 38 of 159, line 145: `mov edi, 40`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555521e <main+34>:    mov    edi,0x28
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x555555559030     93824992251952         ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555223     <main+39>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/12xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 40 (in hex `0x28`) into `edi`. That fills 4 bytes. Before, `edi` held `0x55559040`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555559040` and is now `0x28`. `rip` was `0x55555555521e` and is now `0x555555555223`. The instruction is 5 bytes long (`bf 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 159, line 146: `call Add_Front`

*put it in front*

```text
(gdb) x/i $rip
=> 0x555555555223 <main+39>:    call   0x555555555170 <Add_Front.Add_Front_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x555555559030     93824992251952         ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555170     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555228    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551fc    0x00007fffffffea30
(gdb) x/12xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555228`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Front`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555223` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `28 52 55 55 55 55 00 00`. As a number that is `0x555555555228`.

#### Step 40 of 159, line 55: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555170 <Add_Front.Add_Front_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x555555559030     93824992251952         ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555171     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555228
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555170` and is now `0x555555555171`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 41 of 159, line 56: `mov ebx, edi`

*keep the number*

```text
(gdb) x/i $rip
=> 0x555555555171 <Add_Front.Add_Front_Push_Registers+1>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x28               40                     r10 0x555555559030     93824992251952         ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555228
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is 40 (in hex `0x28`). Before, `ebx` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x28`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 159, line 57: `mov edi, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x555555555173 <Add_Front.Add_Front_Push_Registers+3>:    mov    edi,0x10
(gdb) stepi
(gdb) info registers
  rax 0x555555559050     93824992251984         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x555555559030     93824992251952         ss     0x2b               43
  rcx 0x555555559060     93824992252000         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x10               16                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555178     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555228
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `edi`. That fills 4 bytes. Before, `edi` held 40 (in hex `0x28`). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x28` and is now `0x10`. `rip` was `0x555555555173` and is now `0x555555555178`. The instruction is 5 bytes long (`bf 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 159, line 58: `call malloc wrt ..plt`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Front.Add_Front_Push_Registers+8>:    call   0x555555555060 <malloc@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                   * r10 0x20               32                     ss     0x2b               43
* rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517d     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555228
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `malloc wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559070`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555559050` and is now `0x555555559070`. `rcx` was `0x555555559060` and is now `0x555555559080`. `rdi` was `0x10` and is now `0x555555559060`. `r10` was `0x555555559030` and is now `0x20`. `rip` was `0x555555555178` and is now `0x55555555517d`. The instruction is 5 bytes long (`e8 e3 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 159, line 59: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x55555555517d <Add_Front.Add_Front_Push_Registers+13>:    mov    DWORD PTR [rax+0x8],ebx
(gdb) x/4xb 0x555555559078
0x555555559078:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x20               32                     ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555180     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555228
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/4xb 0x555555559078
0x555555559078:    0x28    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559070`. It calculates `rax+0x8` and gets `0x555555559078`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 40 (in hex `0x28`). Before, the memory at `[rax+Node.number]` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555180`. The instruction is 3 bytes long (`89 58 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559078` were `00 00 00 00` and are now `28 00 00 00`. The lowest byte stands first. As a number that is 40 (in hex `0x28`).

#### Step 45 of 159, line 60: `mov r10, [First]`

*load address of the old first one*

```text
(gdb) x/i $rip
=> 0x555555555180 <Add_Front.Add_Front_Push_Registers+16>:    mov    r10,QWORD PTR [rip+0x2e89]        # 0x555555558010
(gdb) x/8xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                   * r10 0x555555559050     93824992251984         ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555187     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555228
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `First`. It copies 8 bytes from the memory at `[First]` into `r10`. The number is `0x555555559050`. Before, `r10` held 32 (in hex `0x20`). That old number is gone now. The memory at `[First]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x20` and is now `0x555555559050`. `rip` was `0x555555555180` and is now `0x555555555187`. The instruction is 7 bytes long (`4c 8b 15 89 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`First`): `50 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559050`.

#### Step 46 of 159, line 61: `mov [rax+Node.next], r10`

*it comes behind the new one*

```text
(gdb) x/i $rip
=> 0x555555555187 <Add_Front.Add_Front_Push_Registers+23>:    mov    QWORD PTR [rax],r10
(gdb) x/8xb 0x555555559070
0x555555559070:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x555555559050     93824992251984         ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518a     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555228
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555559070
0x555555559070:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559070`. That is the address: `0x555555559070`. It copies 8 bytes from `r10` into the memory at `[rax+Node.next]`. The number is `0x555555559050`. Before, the memory at `[rax+Node.next]` held `0`. That old number is gone now. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555187` and is now `0x55555555518a`. The instruction is 3 bytes long (`4c 89 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559070` were `00 00 00 00 00 00 00 00` and are now `50 90 55 55 55 55 00 00`. The lowest byte stands first. As a number that is `0x555555559050`.

#### Step 47 of 159, line 62: `mov [First], rax`

*the new one is the first now*

```text
(gdb) x/i $rip
=> 0x55555555518a <Add_Front.Add_Front_Push_Registers+26>:    mov    QWORD PTR [rip+0x2e7f],rax        # 0x555555558010
(gdb) x/8xb 0x555555558010
0x555555558010:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x28               40                     r10 0x555555559050     93824992251984         ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555191     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555228
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `First`. It copies 8 bytes from `rax` into the memory at `[First]`. The number is `0x555555559070`. Before, the memory at `[First]` held `0x555555559050`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555518a` and is now `0x555555555191`. The instruction is 7 bytes long (`48 89 05 7f 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`First`) were `50 90 55 55 55 55 00 00` and are now `70 90 55 55 55 55 00 00`. The lowest byte stands first. As a number that is `0x555555559070`.

#### Step 48 of 159, line 64: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555191 <Add_Front.Add_Front_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x0                0                      r10 0x555555559050     93824992251984         ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555192     <Add_Front.Add_Fron…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555228    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551fc    0x00007fffffffea30
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x28` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555191` and is now `0x555555555192`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 49 of 159, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555192 <Add_Front.Add_Front_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x555555559050     93824992251984         ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555228     <main+44>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555228`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555192` and is now `0x555555555228`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `28 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 50 of 159, line 147: `call Show_Chain`

*show the chain*

```text
(gdb) x/i $rip
=> 0x555555555228 <main+44>:    call   0x555555555193 <Show_Chain.Show_Chain_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x555555559050     93824992251984         ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555193     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555522d    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551fc    0x00007fffffffea30
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555522d`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Chain`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555228` and is now `0x555555555193`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `2d 52 55 55 55 55 00 00`. As a number that is `0x55555555522d`.

#### Step 51 of 159, line 77: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555193 <Show_Chain.Show_Chain_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x555555559050     93824992251984         ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555194     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555193` and is now `0x555555555194`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 52 of 159, line 78: `mov rbx, [First]`

*begin with the first node*

```text
(gdb) x/i $rip
=> 0x555555555194 <Show_Chain.Show_Chain_Push_Registers+1>:    mov    rbx,QWORD PTR [rip+0x2e75]        # 0x555555558010
(gdb) x/8xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x555555559070     93824992252016         r10 0x555555559050     93824992251984         ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519b     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `First`. It copies 8 bytes from the memory at `[First]` into `rbx`. The number is `0x555555559070`. Before, `rbx` held `0`. That old number is gone now. The memory at `[First]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x555555559070`. `rip` was `0x555555555194` and is now `0x55555555519b`. The instruction is 7 bytes long (`48 8b 1d 75 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`First`): `70 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559070`.

#### Step 53 of 159, line 80: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555519b <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x555555559050     93824992251984         ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519f     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555559070`, with the number `0`. Secretly it subtracts: 0x555555559070 − 0 = 0x555555559070. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555519b` and is now `0x55555555519f`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 159, line 81: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555519f <Show_Chain.Show_Chain_Next+4>:    je     0x5555555551b7 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x555555559050     93824992251984         ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
  rdi 0x555555559060     93824992252000         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a1     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555519f` and is now `0x5555555551a1`. The instruction is 2 bytes long (`74 16`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 159, line 82: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Show_Chain.Show_Chain_Next+6>:    lea    rdi,[rip+0x2e70]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x555555559050     93824992251984         ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7ffff7e12ae8     140737352116968        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a8     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x555555559060` and is now `0x555555558018`. `rip` was `0x5555555551a1` and is now `0x5555555551a8`. The instruction is 7 bytes long (`48 8d 3d 70 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 159, line 83: `mov esi, [rbx+Node.number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Show_Chain.Show_Chain_Next+13>:    mov    esi,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555559078
0x555555559078:    0x28    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559070     93824992252016         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x555555559050     93824992251984         ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/4xb 0x555555559078
0x555555559078:    0x28    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559070`. It calculates `rbx+0x8` and gets `0x555555559078`. It copies 4 bytes from the memory at `[rbx+Node.number]` into `esi`. The number is 40 (in hex `0x28`). Before, `esi` held `0xf7e12ae8`. That old number is gone now. The memory at `[rbx+Node.number]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7ffff7e12ae8` and is now `0x28`. `rip` was `0x5555555551a8` and is now `0x5555555551ab`. The instruction is 3 bytes long (`8b 73 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559078`: `28 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 40 (in hex `0x28`).

#### Step 57 of 159, line 84: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Chain.Show_Chain_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x555555559050     93824992251984         ss     0x2b               43
  rcx 0x555555559080     93824992252032         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ad     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55559070`.
- **Registers:**  `rax` was `0x555555559070` and is now `0x0`. `rip` was `0x5555555551ab` and is now `0x5555555551ad`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 159, line 85: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551ad <Show_Chain.Show_Chain_Next+18>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x555555559070     93824992252016       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b2     <Show_Chain.Show_Ch…   gs_base 0x0                0
* r8  0x3                3                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x555555559080` and is now `0x0`. `rsi` was `0x28` and is now `0x7fffffffe800`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `r8` was `0x0` and is now `0x3`. `r9` was `0x7ffff7e12ac8` and is now `0x0`. `r10` was `0x555555559050` and is now `0x1010`. `rip` was `0x5555555551ad` and is now `0x5555555551b2`. The instruction is 5 bytes long (`e8 9e fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 159, line 86: `mov rbx, [rbx+Node.next]`

*go to the next node*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Chain.Show_Chain_Next+23>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x555555559070
0x555555559070:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555559050     93824992251984         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b5     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555559070
0x555555559070:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559070`. That is the address: `0x555555559070`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rbx`. The number is `0x555555559050`. Before, `rbx` held `0x555555559070`. That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x555555559070` and is now `0x555555559050`. `rip` was `0x5555555551b2` and is now `0x5555555551b5`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559070`: `50 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559050`.

#### Step 60 of 159, line 87: `jmp .Show_Chain_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <Show_Chain.Show_Chain_Next+26>:    jmp    0x55555555519b <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519b     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Show_Chain_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x5555555551b5` and is now `0x55555555519b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 159, line 80: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555519b <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519f     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555559050`, with the number `0`. Secretly it subtracts: 0x555555559050 − 0 = 0x555555559050. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555519b` and is now `0x55555555519f`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 159, line 81: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555519f <Show_Chain.Show_Chain_Next+4>:    je     0x5555555551b7 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a1     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555519f` and is now `0x5555555551a1`. The instruction is 2 bytes long (`74 16`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 159, line 82: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Show_Chain.Show_Chain_Next+6>:    lea    rdi,[rip+0x2e70]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a8     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558018`. `rip` was `0x5555555551a1` and is now `0x5555555551a8`. The instruction is 7 bytes long (`48 8d 3d 70 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 159, line 83: `mov esi, [rbx+Node.number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Show_Chain.Show_Chain_Next+13>:    mov    esi,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555559058
0x555555559058:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/4xb 0x555555559058
0x555555559058:    0x1e    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559050`. It calculates `rbx+0x8` and gets `0x555555559058`. It copies 4 bytes from the memory at `[rbx+Node.number]` into `esi`. The number is 30 (in hex `0x1e`). Before, `esi` held `0xffffe800` (with a sign that is -6144). That old number is gone now. The memory at `[rbx+Node.number]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe800` and is now `0x1e`. `rip` was `0x5555555551a8` and is now `0x5555555551ab`. The instruction is 3 bytes long (`8b 73 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559058`: `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 65 of 159, line 84: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Chain.Show_Chain_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ad     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x5555555551ab` and is now `0x5555555551ad`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 159, line 85: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551ad <Show_Chain.Show_Chain_Next+18>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b2     <Show_Chain.Show_Ch…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x1e` and is now `0x7fffffffe801`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `r8` was `0x3` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x5555555551ad` and is now `0x5555555551b2`. The instruction is 5 bytes long (`e8 9e fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 159, line 86: `mov rbx, [rbx+Node.next]`

*go to the next node*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Chain.Show_Chain_Next+23>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x555555559050
0x555555559050:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b5     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555559050
0x555555559050:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559050`. That is the address: `0x555555559050`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rbx`. The number is `0x555555559030`. Before, `rbx` held `0x555555559050`. That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x555555559050` and is now `0x555555559030`. `rip` was `0x5555555551b2` and is now `0x5555555551b5`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559050`: `30 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559030`.

#### Step 68 of 159, line 87: `jmp .Show_Chain_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <Show_Chain.Show_Chain_Next+26>:    jmp    0x55555555519b <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519b     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Show_Chain_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x5555555551b5` and is now `0x55555555519b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 159, line 80: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555519b <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519f     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555559030`, with the number `0`. Secretly it subtracts: 0x555555559030 − 0 = 0x555555559030. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555519b` and is now `0x55555555519f`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 159, line 81: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555519f <Show_Chain.Show_Chain_Next+4>:    je     0x5555555551b7 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a1     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555519f` and is now `0x5555555551a1`. The instruction is 2 bytes long (`74 16`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 159, line 82: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Show_Chain.Show_Chain_Next+6>:    lea    rdi,[rip+0x2e70]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a8     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558018`. `rip` was `0x5555555551a1` and is now `0x5555555551a8`. The instruction is 7 bytes long (`48 8d 3d 70 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 159, line 83: `mov esi, [rbx+Node.number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Show_Chain.Show_Chain_Next+13>:    mov    esi,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555559038
0x555555559038:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/4xb 0x555555559038
0x555555559038:    0x14    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559030`. It calculates `rbx+0x8` and gets `0x555555559038`. It copies 4 bytes from the memory at `[rbx+Node.number]` into `esi`. The number is 20 (in hex `0x14`). Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. The memory at `[rbx+Node.number]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x14`. `rip` was `0x5555555551a8` and is now `0x5555555551ab`. The instruction is 3 bytes long (`8b 73 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559038`: `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 73 of 159, line 84: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Chain.Show_Chain_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ad     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x5555555551ab` and is now `0x5555555551ad`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 159, line 85: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551ad <Show_Chain.Show_Chain_Next+18>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b2     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x14` and is now `0x7fffffffe801`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551ad` and is now `0x5555555551b2`. The instruction is 5 bytes long (`e8 9e fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 75 of 159, line 86: `mov rbx, [rbx+Node.next]`

*go to the next node*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Chain.Show_Chain_Next+23>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x555555559030
0x555555559030:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b5     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555559030
0x555555559030:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559030`. That is the address: `0x555555559030`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rbx`. The number is `0x555555559010`. Before, `rbx` held `0x555555559030`. That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x555555559030` and is now `0x555555559010`. `rip` was `0x5555555551b2` and is now `0x5555555551b5`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559030`: `10 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559010`.

#### Step 76 of 159, line 87: `jmp .Show_Chain_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <Show_Chain.Show_Chain_Next+26>:    jmp    0x55555555519b <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519b     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Show_Chain_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x5555555551b5` and is now `0x55555555519b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 159, line 80: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555519b <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519f     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555559010`, with the number `0`. Secretly it subtracts: 0x555555559010 − 0 = 0x555555559010. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555519b` and is now `0x55555555519f`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 159, line 81: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555519f <Show_Chain.Show_Chain_Next+4>:    je     0x5555555551b7 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a1     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555519f` and is now `0x5555555551a1`. The instruction is 2 bytes long (`74 16`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 159, line 82: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Show_Chain.Show_Chain_Next+6>:    lea    rdi,[rip+0x2e70]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a8     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558018`. `rip` was `0x5555555551a1` and is now `0x5555555551a8`. The instruction is 7 bytes long (`48 8d 3d 70 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 159, line 83: `mov esi, [rbx+Node.number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Show_Chain.Show_Chain_Next+13>:    mov    esi,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555559018
0x555555559018:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xa                10                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/4xb 0x555555559018
0x555555559018:    0x0a    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559010`. It calculates `rbx+0x8` and gets `0x555555559018`. That is the place that we call `Form+4096`. It copies 4 bytes from the memory at `[rbx+Node.number]` into `esi`. The number is 10 (in hex `0xa`). Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. The memory at `[rbx+Node.number]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0xa`. `rip` was `0x5555555551a8` and is now `0x5555555551ab`. The instruction is 3 bytes long (`8b 73 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559018` (`Form+4096`): `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 81 of 159, line 84: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Chain.Show_Chain_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xa                10                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ad     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x5555555551ab` and is now `0x5555555551ad`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 159, line 85: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551ad <Show_Chain.Show_Chain_Next+18>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b2     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0xa` and is now `0x7fffffffe801`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551ad` and is now `0x5555555551b2`. The instruction is 5 bytes long (`e8 9e fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 83 of 159, line 86: `mov rbx, [rbx+Node.next]`

*go to the next node*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Chain.Show_Chain_Next+23>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x555555559010
0x555555559010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b5     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555559010
0x555555559010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559010`. That is the address: `0x555555559010`. That is the place that we call `Form+4088`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rbx`. The number is `0`. Before, `rbx` held `0x555555559010`. That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x555555559010` and is now `0x0`. `rip` was `0x5555555551b2` and is now `0x5555555551b5`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559010` (`Form+4088`): `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 84 of 159, line 87: `jmp .Show_Chain_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <Show_Chain.Show_Chain_Next+26>:    jmp    0x55555555519b <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519b     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Show_Chain_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x5555555551b5` and is now `0x55555555519b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 159, line 80: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555519b <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519f     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555519b` and is now `0x55555555519f`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 159, line 81: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555519f <Show_Chain.Show_Chain_Next+4>:    je     0x5555555551b7 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b7     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Chain_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555519f` and is now `0x5555555551b7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 159, line 89: `mov edi, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <Show_Chain.Show_Chain_Done>:    mov    edi,0xa
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551bc     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7d0` (with a sign that is -6192). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0xa`. `rip` was `0x5555555551b7` and is now `0x5555555551bc`. The instruction is 5 bytes long (`bf 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 159, line 90: `call putchar wrt ..plt`

*end the line*

```text
(gdb) x/i $rip
=> 0x5555555551bc <Show_Chain.Show_Chain_Done+5>:    call   0x555555555040 <putchar@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551c1
(gdb) continue
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
* rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c1     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555522d
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0xa`. `rcx` was `0x0` and is now `0x7ffff7e14750`. `rdx` was `0x0` and is now `0x7ffff7e14750`. `rsi` was `0x7fffffffe801` and is now `0x55555555909d`. `rdi` was `0xa` and is now `0x7ffff7e13580`. `rip` was `0x5555555551bc` and is now `0x5555555551c1`. The instruction is 5 bytes long (`e8 7f fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 89 of 159, line 92: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551c1 <Show_Chain.Show_Chain_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551c2     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555522d    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551fc    0x00007fffffffea30
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551c1` and is now `0x5555555551c2`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 90 of 159, line 93: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <Show_Chain.Show_Chain_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555522d     <main+49>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555522d`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551c2` and is now `0x55555555522d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `2d 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 91 of 159, line 148: `mov edi, 20`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555522d <main+49>:    mov    edi,0x14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
* rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555232     <main+54>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 20 (in hex `0x14`) into `edi`. That fills 4 bytes. Before, `edi` held `0xf7e13580`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x14`. `rip` was `0x55555555522d` and is now `0x555555555232`. The instruction is 5 bytes long (`bf 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 159, line 149: `call Remove`

*take it out*

```text
(gdb) x/i $rip
=> 0x555555555232 <main+54>:    call   0x5555555551c3 <Remove.Remove_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551c3     <Remove.Remove_Push…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555237    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551fc    0x00007fffffffea30
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555237`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Remove`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555232` and is now `0x5555555551c3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `37 52 55 55 55 55 00 00`. As a number that is `0x555555555237`.

#### Step 93 of 159, line 105: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551c3 <Remove.Remove_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c4     <Remove.Remove_Push…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x5555555551c3` and is now `0x5555555551c4`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 94 of 159, line 106: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551c4 <Remove.Remove_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551c6     <Remove.Remove_Push…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x0000555555555237    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551c4` and is now `0x5555555551c6`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 95 of 159, line 107: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <Remove.Remove_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551ca     <Remove.Remove_Push…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x5555555551c6` and is now `0x5555555551ca`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 96 of 159, line 108: `lea r12, [First]`

*begin with the first address*

```text
(gdb) x/i $rip
=> 0x5555555551ca <Remove.Remove_Push_Registers+7>:    lea    r12,[rip+0x2e3f]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240      * r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d1     <Remove.Remove_Look>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `r12`. This is the address of `First`.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x555555558010`. `rip` was `0x5555555551ca` and is now `0x5555555551d1`. The instruction is 7 bytes long (`4c 8d 25 3f 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 159, line 110: `mov rbx, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x5555555551d1 <Remove.Remove_Look>:    mov    rbx,QWORD PTR [r12]
(gdb) x/8xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555559070     93824992252016         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d5     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `First`. It copies 8 bytes from the memory at `[r12]` into `rbx`. The number is `0x555555559070`. Before, `rbx` held `0`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x555555559070`. `rip` was `0x5555555551d1` and is now `0x5555555551d5`. The instruction is 4 bytes long (`49 8b 1c 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`First`): `70 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559070`.

#### Step 98 of 159, line 111: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x5555555551d5 <Remove.Remove_Look+4>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d9     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555559070`, with the number `0`. Secretly it subtracts: 0x555555559070 − 0 = 0x555555559070. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551d5` and is now `0x5555555551d9`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 159, line 112: `je .Remove_Pop_Registers`

*yes, the number is not here*

```text
(gdb) x/i $rip
=> 0x5555555551d9 <Remove.Remove_Look+8>:    je     0x5555555551f4 <Remove.Remove_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551db     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551d9` and is now `0x5555555551db`. The instruction is 2 bytes long (`74 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 159, line 113: `cmp [rbx+Node.number], edi`

*is it the right one?*

```text
(gdb) x/i $rip
=> 0x5555555551db <Remove.Remove_Look+10>:    cmp    DWORD PTR [rbx+0x8],edi
(gdb) x/4xb 0x555555559078
0x555555559078:    0x28    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551de     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559078
0x555555559078:    0x28    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559070`. It calculates `rbx+0x8` and gets `0x555555559078`. `cmp` compares the memory at `[rbx+Node.number]`, which holds 40 (in hex `0x28`), with `edi`, which holds 20 (in hex `0x14`). Secretly it subtracts: 40 − 20 = 20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551db` and is now `0x5555555551de`. The instruction is 3 bytes long (`39 7b 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559078`: `28 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 40 (in hex `0x28`).

#### Step 101 of 159, line 114: `je .Remove_Cut`

*yes, take it out*

```text
(gdb) x/i $rip
=> 0x5555555551de <Remove.Remove_Look+13>:    je     0x5555555551e5 <Remove.Remove_Cut>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e0     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551de` and is now `0x5555555551e0`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 159, line 115: `lea r12, [rbx+Node.next]`

*go to the next address*

```text
(gdb) x/i $rip
=> 0x5555555551e0 <Remove.Remove_Look+15>:    lea    r12,[rbx]
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240      * r12 0x555555559070     93824992252016         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e3     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x555555559070`. The result `0x555555559070` goes into `r12`.
- **Registers:**  `r12` was `0x555555558010` and is now `0x555555559070`. `rip` was `0x5555555551e0` and is now `0x5555555551e3`. The instruction is 3 bytes long (`4c 8d 23`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 159, line 116: `jmp .Remove_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x5555555551e3 <Remove.Remove_Look+18>:    jmp    0x5555555551d1 <Remove.Remove_Look>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559070     93824992252016         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d1     <Remove.Remove_Look>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Remove_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x5555555551e3` and is now `0x5555555551d1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 159, line 110: `mov rbx, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x5555555551d1 <Remove.Remove_Look>:    mov    rbx,QWORD PTR [r12]
(gdb) x/8xb 0x555555559070
0x555555559070:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559070     93824992252016         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d5     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559070
0x555555559070:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555559070`. That is the address: `0x555555559070`. It copies 8 bytes from the memory at `[r12]` into `rbx`. The number is `0x555555559050`. Before, `rbx` held `0x555555559070`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x555555559070` and is now `0x555555559050`. `rip` was `0x5555555551d1` and is now `0x5555555551d5`. The instruction is 4 bytes long (`49 8b 1c 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559070`: `50 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559050`.

#### Step 105 of 159, line 111: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x5555555551d5 <Remove.Remove_Look+4>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559070     93824992252016         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d9     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555559050`, with the number `0`. Secretly it subtracts: 0x555555559050 − 0 = 0x555555559050. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551d5` and is now `0x5555555551d9`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 159, line 112: `je .Remove_Pop_Registers`

*yes, the number is not here*

```text
(gdb) x/i $rip
=> 0x5555555551d9 <Remove.Remove_Look+8>:    je     0x5555555551f4 <Remove.Remove_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559070     93824992252016         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551db     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551d9` and is now `0x5555555551db`. The instruction is 2 bytes long (`74 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 159, line 113: `cmp [rbx+Node.number], edi`

*is it the right one?*

```text
(gdb) x/i $rip
=> 0x5555555551db <Remove.Remove_Look+10>:    cmp    DWORD PTR [rbx+0x8],edi
(gdb) x/4xb 0x555555559058
0x555555559058:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559070     93824992252016         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551de     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559058
0x555555559058:    0x1e    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559050`. It calculates `rbx+0x8` and gets `0x555555559058`. `cmp` compares the memory at `[rbx+Node.number]`, which holds 30 (in hex `0x1e`), with `edi`, which holds 20 (in hex `0x14`). Secretly it subtracts: 30 − 20 = 10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551db` and is now `0x5555555551de`. The instruction is 3 bytes long (`39 7b 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559058`: `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 108 of 159, line 114: `je .Remove_Cut`

*yes, take it out*

```text
(gdb) x/i $rip
=> 0x5555555551de <Remove.Remove_Look+13>:    je     0x5555555551e5 <Remove.Remove_Cut>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559070     93824992252016         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e0     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551de` and is now `0x5555555551e0`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 159, line 115: `lea r12, [rbx+Node.next]`

*go to the next address*

```text
(gdb) x/i $rip
=> 0x5555555551e0 <Remove.Remove_Look+15>:    lea    r12,[rbx]
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240      * r12 0x555555559050     93824992251984         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e3     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x555555559050`. The result `0x555555559050` goes into `r12`.
- **Registers:**  `r12` was `0x555555559070` and is now `0x555555559050`. `rip` was `0x5555555551e0` and is now `0x5555555551e3`. The instruction is 3 bytes long (`4c 8d 23`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 159, line 116: `jmp .Remove_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x5555555551e3 <Remove.Remove_Look+18>:    jmp    0x5555555551d1 <Remove.Remove_Look>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559050     93824992251984         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d1     <Remove.Remove_Look>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Remove_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x5555555551e3` and is now `0x5555555551d1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 159, line 110: `mov rbx, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x5555555551d1 <Remove.Remove_Look>:    mov    rbx,QWORD PTR [r12]
(gdb) x/8xb 0x555555559050
0x555555559050:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559050     93824992251984         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d5     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559050
0x555555559050:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555559050`. That is the address: `0x555555559050`. It copies 8 bytes from the memory at `[r12]` into `rbx`. The number is `0x555555559030`. Before, `rbx` held `0x555555559050`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x555555559050` and is now `0x555555559030`. `rip` was `0x5555555551d1` and is now `0x5555555551d5`. The instruction is 4 bytes long (`49 8b 1c 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559050`: `30 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559030`.

#### Step 112 of 159, line 111: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x5555555551d5 <Remove.Remove_Look+4>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559050     93824992251984         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551d9     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555559030`, with the number `0`. Secretly it subtracts: 0x555555559030 − 0 = 0x555555559030. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551d5` and is now `0x5555555551d9`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 159, line 112: `je .Remove_Pop_Registers`

*yes, the number is not here*

```text
(gdb) x/i $rip
=> 0x5555555551d9 <Remove.Remove_Look+8>:    je     0x5555555551f4 <Remove.Remove_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559050     93824992251984         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551db     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551d9` and is now `0x5555555551db`. The instruction is 2 bytes long (`74 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 159, line 113: `cmp [rbx+Node.number], edi`

*is it the right one?*

```text
(gdb) x/i $rip
=> 0x5555555551db <Remove.Remove_Look+10>:    cmp    DWORD PTR [rbx+0x8],edi
(gdb) x/4xb 0x555555559038
0x555555559038:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559050     93824992251984         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551de     <Remove.Remove_Look…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559038
0x555555559038:    0x14    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559030`. It calculates `rbx+0x8` and gets `0x555555559038`. `cmp` compares the memory at `[rbx+Node.number]`, which holds 20 (in hex `0x14`), with `edi`, which holds 20 (in hex `0x14`). Secretly it subtracts: 20 − 20 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551db` and is now `0x5555555551de`. The instruction is 3 bytes long (`39 7b 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559038`: `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 115 of 159, line 114: `je .Remove_Cut`

*yes, take it out*

```text
(gdb) x/i $rip
=> 0x5555555551de <Remove.Remove_Look+13>:    je     0x5555555551e5 <Remove.Remove_Cut>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559050     93824992251984         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e5     <Remove.Remove_Cut>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Remove_Cut`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x5555555551de` and is now `0x5555555551e5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 159, line 118: `mov rax, [rbx+Node.next]`

*load what comes behind it*

```text
(gdb) x/i $rip
=> 0x5555555551e5 <Remove.Remove_Cut>:    mov    rax,QWORD PTR [rbx]
(gdb) x/8xb 0x555555559030
0x555555559030:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559050     93824992251984         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551e8     <Remove.Remove_Cut+…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559030
0x555555559030:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559030`. That is the address: `0x555555559030`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rax`. The number is `0x555555559010`. Before, `rax` held 10 (in hex `0xa`). That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0xa` and is now `0x555555559010`. `rip` was `0x5555555551e5` and is now `0x5555555551e8`. The instruction is 3 bytes long (`48 8b 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559030`: `10 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559010`.

#### Step 117 of 159, line 119: `mov [r12], rax`

*the chain goes on there*

```text
(gdb) x/i $rip
=> 0x5555555551e8 <Remove.Remove_Cut+3>:    mov    QWORD PTR [r12],rax
(gdb) x/8xb 0x555555559050
0x555555559050:    0x30    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559050     93824992251984         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551ec     <Remove.Remove_Cut+…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555559050
0x555555559050:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555559050`. That is the address: `0x555555559050`. It copies 8 bytes from `rax` into the memory at `[r12]`. The number is `0x555555559010`. Before, the memory at `[r12]` held `0x555555559030`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551e8` and is now `0x5555555551ec`. The instruction is 4 bytes long (`49 89 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559050` were `30 90 55 55 55 55 00 00` and are now `10 90 55 55 55 55 00 00`. The lowest byte stands first. As a number that is `0x555555559010`.

#### Step 118 of 159, line 120: `mov rdi, rbx`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x5555555551ec <Remove.Remove_Cut+7>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555559050     93824992251984         es     0x0                0
  rsi 0x55555555909d     93824992252061         r13 0x1                1                      fs     0x0                0
* rdi 0x555555559030     93824992251952         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551ef     <Remove.Remove_Cut+…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x555555559030`. Before, `rdi` held 20 (in hex `0x14`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x14` and is now `0x555555559030`. `rip` was `0x5555555551ec` and is now `0x5555555551ef`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 159, line 121: `call free wrt ..plt`

*give its room back*

```text
(gdb) x/i $rip
=> 0x5555555551ef <Remove.Remove_Cut+10>:    call   0x555555555030 <free@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x5555555551f4
(gdb) continue
(gdb) info registers
* rax 0x0                0                    * r9  0x4a4725d214390f8d 5352288266365767565    cs     0x33               51
  rbx 0x555555559030     93824992251952       * r10 0x21               33                     ss     0x2b               43
* rcx 0x555555559        22906492249          * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0xf                15                     r12 0x555555559050     93824992251984         es     0x0                0
* rsi 0x55555555a0a0     93824992256160         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559030     93824992251952         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551f4     <Remove.Remove_Pop_…   gs_base 0x0                0
* r8  0x20               32                   * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea70    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `free wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555559010` and is now `0x0`. `rcx` was `0x7ffff7e14750` and is now `0x555555559`. `rdx` was `0x7ffff7e14750` and is now `0xf`. `rsi` was `0x55555555909d` and is now `0x55555555a0a0`. `r8` was `0x0` and is now `0x20`. `r9` was `0x0` and is now `0x4a4725d214390f8d`. `r10` was `0x1` and is now `0x21`. `r11` was `0x0` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551ef` and is now `0x5555555551f4`. The instruction is 5 bytes long (`e8 3c fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 120 of 159, line 123: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551f4 <Remove.Remove_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4a4725d214390f8d 5352288266365767565    cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x555555559050     93824992251984         es     0x0                0
  rsi 0x55555555a0a0     93824992256160         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559030     93824992251952         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551f8     <Remove.Remove_Pop_…   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x0000555555555237    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551f4` and is now `0x5555555551f8`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 121 of 159, line 124: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551f8 <Remove.Remove_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4a4725d214390f8d 5352288266365767565    cs     0x33               51
  rbx 0x555555559030     93824992251952         r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                   * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a0a0     93824992256160         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559030     93824992251952         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551fa     <Remove.Remove_Pop_…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555237
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x555555559050` and is now `0x7fffffffeaf8`. `rip` was `0x5555555551f8` and is now `0x5555555551fa`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 122 of 159, line 125: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551fa <Remove.Remove_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4a4725d214390f8d 5352288266365767565    cs     0x33               51
* rbx 0x0                0                      r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a0a0     93824992256160         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559030     93824992251952         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551fb     <Remove.Remove_Pop_…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555237    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551fc    0x00007fffffffea30
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x555555559030` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551fa` and is now `0x5555555551fb`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 123 of 159, line 126: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551fb <Remove.Remove_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4a4725d214390f8d 5352288266365767565    cs     0x33               51
  rbx 0x0                0                      r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a0a0     93824992256160         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559030     93824992251952         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555237     <main+59>           gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555237`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551fb` and is now `0x555555555237`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `37 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 124 of 159, line 150: `call Show_Chain`

*show it again*

```text
(gdb) x/i $rip
=> 0x555555555237 <main+59>:    call   0x555555555193 <Show_Chain.Show_Chain_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4a4725d214390f8d 5352288266365767565    cs     0x33               51
  rbx 0x0                0                      r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a0a0     93824992256160         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559030     93824992251952         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555193     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555523c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551fc    0x00007fffffffea30
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555523c`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Chain`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555237` and is now `0x555555555193`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `3c 52 55 55 55 55 00 00`. As a number that is `0x55555555523c`.

#### Step 125 of 159, line 77: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555193 <Show_Chain.Show_Chain_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4a4725d214390f8d 5352288266365767565    cs     0x33               51
  rbx 0x0                0                      r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a0a0     93824992256160         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559030     93824992251952         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555194     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555193` and is now `0x555555555194`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 126 of 159, line 78: `mov rbx, [First]`

*begin with the first node*

```text
(gdb) x/i $rip
=> 0x555555555194 <Show_Chain.Show_Chain_Push_Registers+1>:    mov    rbx,QWORD PTR [rip+0x2e75]        # 0x555555558010
(gdb) x/8xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4a4725d214390f8d 5352288266365767565    cs     0x33               51
* rbx 0x555555559070     93824992252016         r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a0a0     93824992256160         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559030     93824992251952         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519b     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `First`. It copies 8 bytes from the memory at `[First]` into `rbx`. The number is `0x555555559070`. Before, `rbx` held `0`. That old number is gone now. The memory at `[First]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x555555559070`. `rip` was `0x555555555194` and is now `0x55555555519b`. The instruction is 7 bytes long (`48 8b 1d 75 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`First`): `70 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559070`.

#### Step 127 of 159, line 80: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555519b <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4a4725d214390f8d 5352288266365767565    cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a0a0     93824992256160         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559030     93824992251952         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519f     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555559070`, with the number `0`. Secretly it subtracts: 0x555555559070 − 0 = 0x555555559070. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555519b` and is now `0x55555555519f`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 159, line 81: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555519f <Show_Chain.Show_Chain_Next+4>:    je     0x5555555551b7 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4a4725d214390f8d 5352288266365767565    cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a0a0     93824992256160         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559030     93824992251952         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a1     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555519f` and is now `0x5555555551a1`. The instruction is 2 bytes long (`74 16`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 159, line 82: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Show_Chain.Show_Chain_Next+6>:    lea    rdi,[rip+0x2e70]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4a4725d214390f8d 5352288266365767565    cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a0a0     93824992256160         r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a8     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x555555559030` and is now `0x555555558018`. `rip` was `0x5555555551a1` and is now `0x5555555551a8`. The instruction is 7 bytes long (`48 8d 3d 70 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 159, line 83: `mov esi, [rbx+Node.number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Show_Chain.Show_Chain_Next+13>:    mov    esi,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555559078
0x555555559078:    0x28    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4a4725d214390f8d 5352288266365767565    cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/4xb 0x555555559078
0x555555559078:    0x28    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559070`. It calculates `rbx+0x8` and gets `0x555555559078`. It copies 4 bytes from the memory at `[rbx+Node.number]` into `esi`. The number is 40 (in hex `0x28`). Before, `esi` held `0x5555a0a0`. That old number is gone now. The memory at `[rbx+Node.number]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x55555555a0a0` and is now `0x28`. `rip` was `0x5555555551a8` and is now `0x5555555551ab`. The instruction is 3 bytes long (`8b 73 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559078`: `28 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 40 (in hex `0x28`).

#### Step 131 of 159, line 84: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Chain.Show_Chain_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4a4725d214390f8d 5352288266365767565    cs     0x33               51
  rbx 0x555555559070     93824992252016         r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x28               40                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ad     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x5555555551ab` and is now `0x5555555551ad`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 159, line 85: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551ad <Show_Chain.Show_Chain_Next+18>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x555555559070     93824992252016       * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b2     <Show_Chain.Show_Ch…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x555555559` and is now `0x0`. `rdx` was `0xf` and is now `0x0`. `rsi` was `0x28` and is now `0x7fffffffe801`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `r8` was `0x20` and is now `0x0`. `r9` was `0x4a4725d214390f8d` and is now `0x0`. `r10` was `0x21` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x5555555551ad` and is now `0x5555555551b2`. The instruction is 5 bytes long (`e8 9e fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 133 of 159, line 86: `mov rbx, [rbx+Node.next]`

*go to the next node*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Chain.Show_Chain_Next+23>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x555555559070
0x555555559070:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b5     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555559070
0x555555559070:    0x50    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559070`. That is the address: `0x555555559070`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rbx`. The number is `0x555555559050`. Before, `rbx` held `0x555555559070`. That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x555555559070` and is now `0x555555559050`. `rip` was `0x5555555551b2` and is now `0x5555555551b5`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559070`: `50 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559050`.

#### Step 134 of 159, line 87: `jmp .Show_Chain_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <Show_Chain.Show_Chain_Next+26>:    jmp    0x55555555519b <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519b     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Show_Chain_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x5555555551b5` and is now `0x55555555519b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 159, line 80: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555519b <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519f     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555559050`, with the number `0`. Secretly it subtracts: 0x555555559050 − 0 = 0x555555559050. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555519b` and is now `0x55555555519f`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 159, line 81: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555519f <Show_Chain.Show_Chain_Next+4>:    je     0x5555555551b7 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a1     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555519f` and is now `0x5555555551a1`. The instruction is 2 bytes long (`74 16`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 159, line 82: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Show_Chain.Show_Chain_Next+6>:    lea    rdi,[rip+0x2e70]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a8     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558018`. `rip` was `0x5555555551a1` and is now `0x5555555551a8`. The instruction is 7 bytes long (`48 8d 3d 70 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 159, line 83: `mov esi, [rbx+Node.number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Show_Chain.Show_Chain_Next+13>:    mov    esi,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555559058
0x555555559058:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/4xb 0x555555559058
0x555555559058:    0x1e    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559050`. It calculates `rbx+0x8` and gets `0x555555559058`. It copies 4 bytes from the memory at `[rbx+Node.number]` into `esi`. The number is 30 (in hex `0x1e`). Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. The memory at `[rbx+Node.number]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x1e`. `rip` was `0x5555555551a8` and is now `0x5555555551ab`. The instruction is 3 bytes long (`8b 73 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559058`: `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 139 of 159, line 84: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Chain.Show_Chain_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ad     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x5555555551ab` and is now `0x5555555551ad`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 140 of 159, line 85: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551ad <Show_Chain.Show_Chain_Next+18>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559050     93824992251984         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b2     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x1e` and is now `0x7fffffffe801`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551ad` and is now `0x5555555551b2`. The instruction is 5 bytes long (`e8 9e fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 141 of 159, line 86: `mov rbx, [rbx+Node.next]`

*go to the next node*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Chain.Show_Chain_Next+23>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x555555559050
0x555555559050:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b5     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555559050
0x555555559050:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559050`. That is the address: `0x555555559050`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rbx`. The number is `0x555555559010`. Before, `rbx` held `0x555555559050`. That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x555555559050` and is now `0x555555559010`. `rip` was `0x5555555551b2` and is now `0x5555555551b5`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559050`: `10 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559010`.

#### Step 142 of 159, line 87: `jmp .Show_Chain_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <Show_Chain.Show_Chain_Next+26>:    jmp    0x55555555519b <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519b     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Show_Chain_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x5555555551b5` and is now `0x55555555519b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 159, line 80: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555519b <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519f     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555559010`, with the number `0`. Secretly it subtracts: 0x555555559010 − 0 = 0x555555559010. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555519b` and is now `0x55555555519f`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 159, line 81: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555519f <Show_Chain.Show_Chain_Next+4>:    je     0x5555555551b7 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a1     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555519f` and is now `0x5555555551a1`. The instruction is 2 bytes long (`74 16`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 145 of 159, line 82: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Show_Chain.Show_Chain_Next+6>:    lea    rdi,[rip+0x2e70]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a8     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558018`. `rip` was `0x5555555551a1` and is now `0x5555555551a8`. The instruction is 7 bytes long (`48 8d 3d 70 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 159, line 83: `mov esi, [rbx+Node.number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Show_Chain.Show_Chain_Next+13>:    mov    esi,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555559018
0x555555559018:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xa                10                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/4xb 0x555555559018
0x555555559018:    0x0a    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559010`. It calculates `rbx+0x8` and gets `0x555555559018`. That is the place that we call `Form+4096`. It copies 4 bytes from the memory at `[rbx+Node.number]` into `esi`. The number is 10 (in hex `0xa`). Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. The memory at `[rbx+Node.number]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0xa`. `rip` was `0x5555555551a8` and is now `0x5555555551ab`. The instruction is 3 bytes long (`8b 73 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559018` (`Form+4096`): `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 147 of 159, line 84: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Show_Chain.Show_Chain_Next+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xa                10                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ad     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x5555555551ab` and is now `0x5555555551ad`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 159, line 85: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551ad <Show_Chain.Show_Chain_Next+18>:    call   0x555555555050 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b2     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0xa` and is now `0x7fffffffe801`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551ad` and is now `0x5555555551b2`. The instruction is 5 bytes long (`e8 9e fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 149 of 159, line 86: `mov rbx, [rbx+Node.next]`

*go to the next node*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Chain.Show_Chain_Next+23>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x555555559010
0x555555559010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b5     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/8xb 0x555555559010
0x555555559010:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559010`. That is the address: `0x555555559010`. That is the place that we call `Form+4088`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rbx`. The number is `0`. Before, `rbx` held `0x555555559010`. That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x555555559010` and is now `0x0`. `rip` was `0x5555555551b2` and is now `0x5555555551b5`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559010` (`Form+4088`): `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 150 of 159, line 87: `jmp .Show_Chain_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <Show_Chain.Show_Chain_Next+26>:    jmp    0x55555555519b <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519b     <Show_Chain.Show_Ch…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555523c
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551fc
(gdb) x/12xb 0x555555558010
0x555555558010:    0x70    0x90    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Show_Chain_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x5555555551b5` and is now `0x55555555519b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `tree.asm`: the source code

```nasm
;
; FILE: tree.asm
;
; DESCRIPTION:
; A tree that keeps its numbers in order.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

struc Node                                                      ; one part of the tree
.left:
  resq      1                                                   ; address of the smaller side, or 0
.right:
  resq      1                                                   ; address of the larger side, or 0
.number:
  resd      1                                                   ; what it holds
  alignb    8                                                   ; 4 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Root:
  dq        0                                                   ; address of the top node, or 0
Form:
  db        "%d ", 0                                            ; one number
Numbers:
  dd        50, 30, 80, 20, 40, 90, 70                          ; seven numbers
Text:
  db        "found %d after %d questions", 10, 0                ; line for a search

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a number into the tree.
;
; @details r12 is the address of the place where the next address stands.
;
; @param   edi  the number
; @retval  None
;
Add_Node:
.Add_Node_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       ebx, edi                                            ; keep the number
  lea       r12, [Root]                                         ; begin at the root
.Add_Node_Look:
  mov       rax, [r12]                                          ; load address of the node
  cmp       rax, 0                                              ; is this place free?
  je        .Add_Node_Make                                      ; yes, the number belongs here
  lea       r12, [rax+Node.left]                                ; expect the smaller side
  cmp       ebx, [rax+Node.number]                              ; compare both numbers
  jl        .Add_Node_Look                                      ; it is smaller, go there
  lea       r12, [rax+Node.right]                               ; take the larger side
  jmp       .Add_Node_Look                                      ; look again
.Add_Node_Make:
  mov       edi, Node_size                                      ; load the size of one node
  call      malloc wrt ..plt                                    ; ask for a room
  mov       qword [rax+Node.left], 0                            ; nothing on the smaller side
  mov       qword [rax+Node.right], 0                           ; nothing on the larger side
  mov       [rax+Node.number], ebx                              ; store the number
  mov       [r12], rax                                          ; hang it into the tree
.Add_Node_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows a tree from the smallest to the largest number.
;
; @details First the left side, then the node, then the right side.
;
; @param   rdi  address of the node, or 0
; @retval  None
;
Show_Tree:
.Show_Tree_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       rbx, rdi                                            ; keep the address
  cmp       rbx, 0                                              ; is there nothing?
  je        .Show_Tree_Pop_Registers                            ; then there is nothing to do
  mov       rdi, [rbx+Node.left]                                ; load the smaller side
  call      Show_Tree                                           ; show all of it
  lea       rdi, [Form]                                         ; load address of the line
  mov       esi, [rbx+Node.number]                              ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  mov       rdi, [rbx+Node.right]                               ; load the larger side
  call      Show_Tree                                           ; show all of it
.Show_Tree_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Searches a number in the tree.
;
; @details Every question throws one side away.
;
; @param   edi  the number
; @retval  eax  1 if it is there, r10d  how many questions
;
Find_Node:
.Find_Node_Start:
  mov       r11, [Root]                                         ; begin at the root
  xor       r10d, r10d                                          ; no question yet
  xor       eax, eax                                            ; expect that it is not there
.Find_Node_Look:
  cmp       r11, 0                                              ; is this the end?
  je        .Find_Node_Done                                     ; yes, it is not there
  inc       r10d                                                ; count the question
  cmp       edi, [r11+Node.number]                              ; compare both numbers
  je        .Find_Node_Yes                                      ; found
  jl        .Find_Node_Left                                     ; it must be on the smaller side
  mov       r11, [r11+Node.right]                               ; go to the larger side
  jmp       .Find_Node_Look                                     ; look again
.Find_Node_Left:
  mov       r11, [r11+Node.left]                                ; go to the smaller side
  jmp       .Find_Node_Look                                     ; look again
.Find_Node_Yes:
  mov       eax, 1                                              ; it is there
.Find_Node_Done:
  ret                                                           ; return to caller

;
; @brief   Builds a tree, shows it and searches 40.
;
; @details The numbers come in without any order.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  xor       ebx, ebx                                            ; begin with number 0
.main_Next:
  lea       rax, [Numbers]                                      ; load address of the list
  mov       edi, [rax+rbx*4]                                    ; load one number
  call      Add_Node                                            ; put it into the tree
  inc       ebx                                                 ; go to the next one
  cmp       ebx, 7                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Show:
  mov       rdi, [Root]                                         ; load address of the top
  call      Show_Tree                                           ; show everything
  mov       edi, 10                                             ; load the letter
  call      putchar wrt ..plt                                   ; end the line
  mov       edi, 40                                             ; load the number
  call      Find_Node                                           ; search it
  mov       esi, eax                                            ; load the answer
  mov       edx, r10d                                           ; load the questions
  lea       rdi, [Text]                                         ; load address of the line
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
| 14       | `extern malloc`                                           | `malloc` is not in this file. The linker finds it in a library. |
| 15       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `extern putchar`                                          | `putchar` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `struc Node`                                              | It begins the plan of a thing with several fields, called `Node`. It makes no bytes. NASM only counts the distances of the fields. |
| 21       | `.left:`                                                  | A name for this place inside the data.                       |
| 22       | `resq 1`                                                  | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 23       | `.right:`                                                 | A name for this place inside the data.                       |
| 24       | `resq 1`                                                  | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 25       | `.number:`                                                | A name for this place inside the data.                       |
| 26       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 27       | `alignb 8`                                                | It leaves bytes empty until the address is divisible by 8.   |
| 28       | `endstruc`                                                | The plan ends here. NASM now also knows `Node_size`, the number of bytes of one whole thing. |
| 34       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 35       | `Root:`                                                   | A name for the memory that follows. In the code, `Root` is the address of its first byte, and `[Root]` is what lies there. |
| 36       | `dq 0`                                                    | It writes a number into memory. `dq` means 8 bytes for each number. |
| 37       | `Form:`                                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 38       | `db "%d ", 0`                                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 39       | `Numbers:`                                                | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 40       | `dd 50, 30, 80, 20, 40, 90, 70`                           | It writes 7 numbers into memory. `dd` means 4 bytes for each number. |
| 41       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 42       | `db "found %d after %d questions", 10, 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 48       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 58       | `Add_Node:`                                               | The function `Add_Node` begins here. What it does: Puts a number into the tree. |
| 59       | `.Add_Node_Push_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Node_Push_Registers`. |
| 60       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 61       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 62       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 63       | `mov ebx, edi`                                            | It copies the number in `edi` into `ebx`. `edi` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 64       | `lea r12, [Root]`                                         | It works out the address of `Root` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `.Add_Node_Look:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Node_Look`. |
| 66       | `mov rax, [r12]`                                          | It goes to the memory at the address in `r12`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 67       | `cmp rax, 0`                                              | It compares the number in `rax` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 68       | `je .Add_Node_Make`                                       | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Add_Node_Make`. If no, it simply goes on with the next line. |
| 69       | `lea r12, [rax+Node.left]`                                | It works out the address in `rax` plus the distance of the field `Node.left` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `cmp ebx, [rax+Node.number]`                              | It compares the number in `ebx` (4 bytes) with the number in memory at the address in `rax` plus the distance of the field `Node.number`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 71       | `jl .Add_Node_Look`                                       | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Add_Node_Look`. If no, it simply goes on with the next line. |
| 72       | `lea r12, [rax+Node.right]`                               | It works out the address in `rax` plus the distance of the field `Node.right` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 73       | `jmp .Add_Node_Look`                                      | It jumps to `.Add_Node_Look`, always, without a question. The program goes on there. No flag changes. |
| 74       | `.Add_Node_Make:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Node_Make`. |
| 75       | `mov edi, Node_size`                                      | It puts the number `Node_size` (the bytes of one whole `Node`) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 76       | `call malloc wrt ..plt`                                   | It calls the function `malloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `malloc`. When `malloc` is done, its `ret` comes back to the next line. What `malloc` does: gives room on the heap. The words `wrt ..plt` let the linker find it in a library. |
| 77       | `mov qword [rax+Node.left], 0`                            | It copies the number 0 into the memory at the address in `rax` plus the distance of the field `Node.left` (8 bytes). The old number there is gone. No flag changes. |
| 78       | `mov qword [rax+Node.right], 0`                           | It copies the number 0 into the memory at the address in `rax` plus the distance of the field `Node.right` (8 bytes). The old number there is gone. No flag changes. |
| 79       | `mov [rax+Node.number], ebx`                              | It copies the number in `ebx` into the memory at the address in `rax` plus the distance of the field `Node.number` (4 bytes). The old number there is gone. No flag changes. |
| 80       | `mov [r12], rax`                                          | It copies the number in `rax` into the memory at the address in `r12` (8 bytes). The old number there is gone. No flag changes. |
| 81       | `.Add_Node_Pop_Registers:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Node_Pop_Registers`. |
| 82       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 83       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 84       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 85       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 95       | `Show_Tree:`                                              | The function `Show_Tree` begins here. What it does: Shows a tree from the smallest to the largest number. |
| 96       | `.Show_Tree_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Tree_Push_Registers`. |
| 97       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 98       | `mov rbx, rdi`                                            | It copies the number in `rdi` into `rbx`. `rdi` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 99       | `cmp rbx, 0`                                              | It compares the number in `rbx` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 100      | `je .Show_Tree_Pop_Registers`                             | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Show_Tree_Pop_Registers`. If no, it simply goes on with the next line. |
| 101      | `mov rdi, [rbx+Node.left]`                                | It goes to the memory at the address in `rbx` plus the distance of the field `Node.left`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 102      | `call Show_Tree`                                          | It calls the function `Show_Tree`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Tree`. When `Show_Tree` is done, its `ret` comes back to the next line. What `Show_Tree` does: Shows a tree from the smallest to the largest number. |
| 103      | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 104      | `mov esi, [rbx+Node.number]`                              | It goes to the memory at the address in `rbx` plus the distance of the field `Node.number`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 105      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 106      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 107      | `mov rdi, [rbx+Node.right]`                               | It goes to the memory at the address in `rbx` plus the distance of the field `Node.right`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 108      | `call Show_Tree`                                          | It calls the function `Show_Tree`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Tree`. When `Show_Tree` is done, its `ret` comes back to the next line. What `Show_Tree` does: Shows a tree from the smallest to the largest number. |
| 109      | `.Show_Tree_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Tree_Pop_Registers`. |
| 110      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 111      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 121      | `Find_Node:`                                              | The function `Find_Node` begins here. What it does: Searches a number in the tree. |
| 122      | `.Find_Node_Start:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Node_Start`. |
| 123      | `mov r11, [Root]`                                         | It goes to the memory at the place that is called `Root`, reads 8 bytes and copies them into `r11`. The memory keeps its number. The old number in `r11` is gone. No flag changes. |
| 124      | `xor r10d, r10d`                                          | It compares `r10d` with itself, bit by bit. Equal bits give 0, so `r10d` becomes 0. This is the short way to write 0 into a register. Writing to `r10d` sets the upper half of `r10` to 0. ZF becomes 1. |
| 125      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 126      | `.Find_Node_Look:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Node_Look`. |
| 127      | `cmp r11, 0`                                              | It compares the number in `r11` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 128      | `je .Find_Node_Done`                                      | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Find_Node_Done`. If no, it simply goes on with the next line. |
| 129      | `inc r10d`                                                | It adds 1 to `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 130      | `cmp edi, [r11+Node.number]`                              | It compares the number in `edi` (4 bytes) with the number in memory at the address in `r11` plus the distance of the field `Node.number`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 131      | `je .Find_Node_Yes`                                       | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Find_Node_Yes`. If no, it simply goes on with the next line. |
| 132      | `jl .Find_Node_Left`                                      | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Find_Node_Left`. If no, it simply goes on with the next line. |
| 133      | `mov r11, [r11+Node.right]`                               | It goes to the memory at the address in `r11` plus the distance of the field `Node.right`, reads 8 bytes and copies them into `r11`. The memory keeps its number. The old number in `r11` is gone. No flag changes. |
| 134      | `jmp .Find_Node_Look`                                     | It jumps to `.Find_Node_Look`, always, without a question. The program goes on there. No flag changes. |
| 135      | `.Find_Node_Left:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Node_Left`. |
| 136      | `mov r11, [r11+Node.left]`                                | It goes to the memory at the address in `r11` plus the distance of the field `Node.left`, reads 8 bytes and copies them into `r11`. The memory keeps its number. The old number in `r11` is gone. No flag changes. |
| 137      | `jmp .Find_Node_Look`                                     | It jumps to `.Find_Node_Look`, always, without a question. The program goes on there. No flag changes. |
| 138      | `.Find_Node_Yes:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Node_Yes`. |
| 139      | `mov eax, 1`                                              | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 140      | `.Find_Node_Done:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Node_Done`. |
| 141      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 151      | `main:`                                                   | The function `main` begins here. What it does: Builds a tree, shows it and searches 40. |
| 152      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 153      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 154      | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 155      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 156      | `lea rax, [Numbers]`                                      | It works out the address of `Numbers` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 157      | `mov edi, [rax+rbx*4]`                                    | It goes to the memory at the address in `rax` plus `rbx` times 4, reads 4 bytes and copies them into `edi`. The memory keeps its number. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 158      | `call Add_Node`                                           | It calls the function `Add_Node`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Node`. When `Add_Node` is done, its `ret` comes back to the next line. What `Add_Node` does: Puts a number into the tree. |
| 159      | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 160      | `cmp ebx, 7`                                              | It compares the number in `ebx` (4 bytes) with the number 7. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 161      | `jl .main_Next`                                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 162      | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 163      | `mov rdi, [Root]`                                         | It goes to the memory at the place that is called `Root`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 164      | `call Show_Tree`                                          | It calls the function `Show_Tree`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Tree`. When `Show_Tree` is done, its `ret` comes back to the next line. What `Show_Tree` does: Shows a tree from the smallest to the largest number. |
| 165      | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 166      | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 167      | `mov edi, 40`                                             | It puts the number 40 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 168      | `call Find_Node`                                          | It calls the function `Find_Node`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Node`. When `Find_Node` is done, its `ret` comes back to the next line. What `Find_Node` does: Searches a number in the tree. |
| 169      | `mov esi, eax`                                            | It copies the number in `eax` into `esi`. `eax` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 170      | `mov edx, r10d`                                           | It copies the number in `r10d` into `edx`. `r10d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 171      | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 172      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 173      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 174      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 175      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 176      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 177      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 183      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `tree` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK055
$ nasm -f elf64 tree.asm
$ gcc tree.o -o tree
$ gdb -q ./tree
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555520c in main ()
(gdb) x/i $rip
=> 0x55555555520c <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 55 tree
```

#### Step 1 of 426, line 153: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555520c <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555520d     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x55555555520c` and is now `0x55555555520d`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 426, line 154: `xor ebx, ebx`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x55555555520d <main+1>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555520f     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555520d` and is now `0x55555555520f`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 426, line 156: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x55555555520f <main.main_Next>:    lea    rax,[rip+0x2e06]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
* rax 0x55555555801c     93824992247836         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555216     <main.main_Next+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x55555555801c`. `rip` was `0x55555555520f` and is now `0x555555555216`. The instruction is 7 bytes long (`48 8d 05 06 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 426, line 157: `mov edi, [rax+rbx*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x555555555216 <main.main_Next+7>:    mov    edi,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555219     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x55555555801c` and `rbx` holds `0`. It calculates `rax+rbx*4` and gets `0x55555555801c`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `edi`. The number is 50 (in hex `0x32`). Before, `edi` held `1`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x32`. `rip` was `0x555555555216` and is now `0x555555555219`. The instruction is 3 bytes long (`8b 3c 98`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801c` (`Numbers`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 5 of 426, line 158: `call Add_Node`

*put it into the tree*

```text
(gdb) x/i $rip
=> 0x555555555219 <main.main_Next+10>:    call   0x555555555160 <Add_Node.Add_Node_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555160     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555520c    0x00007fffffffea30
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555521e`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Node`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555219` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `1e 52 55 55 55 55 00 00`. As a number that is `0x55555555521e`.

#### Step 6 of 426, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555160 <Add_Node.Add_Node_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555161     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555520c
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555160` and is now `0x555555555161`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 7 of 426, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555161 <Add_Node.Add_Node_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555163     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x000055555555521e    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555161` and is now `0x555555555163`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 8 of 426, line 62: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555163 <Add_Node.Add_Node_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555167     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555163` and is now `0x555555555167`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 9 of 426, line 63: `mov ebx, edi`

*keep the number*

```text
(gdb) x/i $rip
=> 0x555555555167 <Add_Node.Add_Node_Push_Registers+7>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x55555555801c     93824992247836         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x32               50                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555169     <Add_Node.Add_Node_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x000055555555521e
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is 50 (in hex `0x32`). Before, `ebx` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x32`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 150 of the 159 steps of `chain`.** You find all of them in the extra book [41-links.pdf](../textbook/steps/41-links.pdf).

**This page shows the steps 1 to 9 of the 426 steps of `tree`.** You find all of them in the extra book [41-links.pdf](../textbook/steps/41-links.pdf).

The other steps follow in [Week 56a](../WEEK056/WEEK056a.md).

---

## More Programs

The extra book [41-links.pdf](../textbook/steps/41-links.pdf) shows the steps of the other programs of this chapter, too: `broken` (22), `fixed` (27), `height` (542), `order` (22), `snake` (460), `turn` (134).

[Back to Week 55](WEEK055.md)
