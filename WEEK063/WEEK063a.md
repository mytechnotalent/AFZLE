# Week 63a: Every Line and Every Step in GDB

This is the second notebook of [Week 63](WEEK063.md), *Threads: A Second Worker and the Lost Steps*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `locked.asm`: the source code

```nasm
;
; FILE: locked.asm
;
; DESCRIPTION:
; Two threads count, and no step gets lost.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern pthread_create                                           ; starts a thread
extern pthread_join                                             ; waits for a thread

global main                                                     ; let the linker see main

ROUNDS                        equ 1000000                       ; how often each thread counts

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Counter:
  dd        0                                                   ; both threads count here
Text:
  db        "counted %d of %d", 10, 0                           ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds 1 to the counter a million times.
;
; @details Nobody can come in between.
;
; @param   rdi  a number that it does not need
; @retval  eax  0
;
Work:
.Work_Start:
  mov       r10d, ROUNDS                                        ; load the rounds
.Work_Next:
  lock      inc dword [Counter]                                 ; add 1 in one single step
  dec       r10d                                                ; one round less
  jnz       .Work_Next                                          ; repeat for all
  xor       eax, eax                                            ; load 0, all is well
  ret                                                           ; the thread ends here

;
; @brief   Starts a function as a thread of its own.
;
; @details It returns at once. Both run at the same time now.
;
; @param   rdi  address of the function
; @param   rsi  a number for it
; @retval  rax  name of the thread
;
Start_Thread:
.Start_Thread_Push_Registers:
  sub       rsp, 24                                             ; room for the name of the thread
  mov       rdx, rdi                                            ; place 3: the function
  mov       rcx, rsi                                            ; place 4: the number for it
  mov       rdi, rsp                                            ; place 1: room for the name
  xor       esi, esi                                            ; place 2: nothing special
  call      pthread_create wrt ..plt                            ; ask Linux
  mov       rax, [rsp]                                          ; load the name
.Start_Thread_Pop_Registers:
  add       rsp, 24                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Waits until a thread is at its end.
;
; @details While it waits, it needs no time of the processor.
;
; @param   rdi  name of the thread
; @retval  None
;
Wait_For:
.Wait_For_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  xor       esi, esi                                            ; we don't need its answer
  call      pthread_join wrt ..plt                              ; wait
.Wait_For_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Lets two threads count to the same place.
;
; @details The word lock makes one step out of three.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Work]                                         ; load address of the function
  mov       esi, 0                                              ; load the number for it
  call      Start_Thread                                        ; start the first one
  mov       rbx, rax                                            ; keep its name
  lea       rdi, [Work]                                         ; load address of the function
  mov       esi, 1                                              ; load the number for it
  call      Start_Thread                                        ; start the second one
  mov       r12, rax                                            ; keep its name
  mov       rdi, rbx                                            ; load the first name
  call      Wait_For                                            ; wait for its end
  mov       rdi, r12                                            ; load the second name
  call      Wait_For                                            ; wait for its end
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [Counter]                                      ; load the counter
  mov       edx, 2*ROUNDS                                       ; load the right number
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
| 15       | `extern pthread_create`                                   | `pthread_create` is not in this file. The linker finds it in a library. |
| 16       | `extern pthread_join`                                     | `pthread_join` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `ROUNDS equ 1000000`                                      | It gives a number a name: `ROUNDS` means `1000000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Counter:`                                                | A name for the memory that follows. In the code, `Counter` is the address of its first byte, and `[Counter]` is what lies there. |
| 28       | `dd 0`                                                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 29       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 30       | `db "counted %d of %d", 10, 0`                            | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 36       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 46       | `Work:`                                                   | The function `Work` begins here. What it does: Adds 1 to the counter a million times. |
| 47       | `.Work_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Start`. |
| 48       | `mov r10d, ROUNDS`                                        | It puts the number `ROUNDS` (that is 1000000) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 49       | `.Work_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Next`. |
| 50       | `lock inc dword [Counter]`                                | `lock` keeps all other processors away from this memory until the instruction is done. It adds 1 to the memory at the place that is called `Counter` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 51       | `dec r10d`                                                | It subtracts 1 from `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 52       | `jnz .Work_Next`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Work_Next`. If no, it simply goes on with the next line. |
| 53       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 54       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 65       | `Start_Thread:`                                           | The function `Start_Thread` begins here. What it does: Starts a function as a thread of its own. |
| 66       | `.Start_Thread_Push_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Push_Registers`. |
| 67       | `sub rsp, 24`                                             | It makes `rsp` 24 smaller. That takes 24 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 68       | `mov rdx, rdi`                                            | It copies the number in `rdi` into `rdx`. `rdi` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 69       | `mov rcx, rsi`                                            | It copies the number in `rsi` into `rcx`. `rsi` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 70       | `mov rdi, rsp`                                            | It copies the number in `rsp` into `rdi`. `rsp` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 71       | `xor esi, esi`                                            | It compares `esi` with itself, bit by bit. Equal bits give 0, so `esi` becomes 0. This is the short way to write 0 into a register. Writing to `esi` sets the upper half of `rsi` to 0. ZF becomes 1. |
| 72       | `call pthread_create wrt ..plt`                           | It calls the function `pthread_create`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `pthread_create`. When `pthread_create` is done, its `ret` comes back to the next line. What `pthread_create` does: starts a thread. The words `wrt ..plt` let the linker find it in a library. |
| 73       | `mov rax, [rsp]`                                          | It goes to the memory at the address in `rsp`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 74       | `.Start_Thread_Pop_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Pop_Registers`. |
| 75       | `add rsp, 24`                                             | It adds 24 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 76       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 86       | `Wait_For:`                                               | The function `Wait_For` begins here. What it does: Waits until a thread is at its end. |
| 87       | `.Wait_For_Push_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Push_Registers`. |
| 88       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 89       | `xor esi, esi`                                            | It compares `esi` with itself, bit by bit. Equal bits give 0, so `esi` becomes 0. This is the short way to write 0 into a register. Writing to `esi` sets the upper half of `rsi` to 0. ZF becomes 1. |
| 90       | `call pthread_join wrt ..plt`                             | It calls the function `pthread_join`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `pthread_join`. When `pthread_join` is done, its `ret` comes back to the next line. What `pthread_join` does: waits for a thread. The words `wrt ..plt` let the linker find it in a library. |
| 91       | `.Wait_For_Pop_Registers:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Pop_Registers`. |
| 92       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 93       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 103      | `main:`                                                   | The function `main` begins here. What it does: Lets two threads count to the same place. |
| 104      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 105      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 106      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 107      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 108      | `lea rdi, [Work]`                                         | It works out the address of `Work` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 109      | `mov esi, 0`                                              | It puts the number 0 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 110      | `call Start_Thread`                                       | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 111      | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 112      | `lea rdi, [Work]`                                         | It works out the address of `Work` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 113      | `mov esi, 1`                                              | It puts the number 1 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 114      | `call Start_Thread`                                       | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 115      | `mov r12, rax`                                            | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 116      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 117      | `call Wait_For`                                           | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 118      | `mov rdi, r12`                                            | It copies the number in `r12` into `rdi`. `r12` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 119      | `call Wait_For`                                           | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 120      | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 121      | `mov esi, [Counter]`                                      | It goes to the memory at the place that is called `Counter`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 122      | `mov edx, 2*ROUNDS`                                       | It puts the number `2*ROUNDS` into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 123      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 124      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 125      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 126      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 127      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 128      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 129      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 130      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 136      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `locked` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK063
$ nasm -f elf64 locked.asm
$ gcc locked.o -o locked
$ gdb -q ./locked
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00005555555551a2 in main ()
(gdb) x/i $rip
=> 0x5555555551a2 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 63 locked
```

> **This program has more than one thread.** While you do one step, the other thread works, too, and the system decides who comes first. So your steps can come in another order than ours, and a loop that waits can turn more often or less often. That is not a mistake. It is exactly what this lesson is about. Go by the line that `x/i $rip` shows, and find its words in the steps of the book.

#### Step 1 of 62, line 105: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a2 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x5555555551a3     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
0x7fffffffe8c0:    0x00007fffffffe900    0x00007ffff7fe2d46
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe898` becomes `0x7fffffffe890`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe890`. `rip` was `0x5555555551a2` and is now `0x5555555551a3`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe890`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 62, line 106: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a3 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe888     0x7fffffffe888       * rip    0x5555555551a5     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe888:    0x00007fffffffe9c8    0x0000000000000000
0x7fffffffe898:    0x00007ffff7c2a601    0x00007fffffffe980
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001f7fc0000
0x7fffffffe8b8:    0x00005555555551a2    0x00007fffffffe900
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe890` becomes `0x7fffffffe888`. Then the number `0x7fffffffe9c8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe890` and is now `0x7fffffffe888`. `rip` was `0x5555555551a3` and is now `0x5555555551a5`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe888`, holds `c8 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe9c8`.

#### Step 3 of 62, line 107: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a5 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551a9     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe888`. The processor calculates 0x7fffffffe888 − 8 = 0x7fffffffe880 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe888` and is now `0x7fffffffe880`. `rip` was `0x5555555551a5` and is now `0x5555555551a9`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 62, line 108: `lea rdi, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x5555555551a9 <main+7>:    lea    rdi,[rip+0xffffffffffffffb0]        # 0x555555555160 <Work.Work_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
* rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551b0     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555160` goes into `rdi`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555555160`. `rip` was `0x5555555551a9` and is now `0x5555555551b0`. The instruction is 7 bytes long (`48 8d 3d b0 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 62, line 109: `mov esi, 0`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <main+14>:    mov    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551b5     <main+19>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0` into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe9c8` (with a sign that is -5688). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe9c8` and is now `0x0`. `rip` was `0x5555555551b0` and is now `0x5555555551b5`. The instruction is 5 bytes long (`be 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 62, line 110: `call Start_Thread`

*start the first one*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <main+19>:    call   0x555555555175 <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x555555555175     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00005555555551ba    0x0000000000000000
0x7fffffffe888:    0x00007fffffffe9c8    0x0000000000000000
0x7fffffffe898:    0x00007ffff7c2a601    0x00007fffffffe980
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ba`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe880` and is now `0x7fffffffe878`. `rip` was `0x5555555551b5` and is now `0x555555555175`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe878`, holds `ba 51 55 55 55 55 00 00`. As a number that is `0x5555555551ba`.

#### Step 7 of 62, line 67: `sub rsp, 24`

*room for the name of the thread*

```text
(gdb) x/i $rip
=> 0x555555555175 <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555555179     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x0000000000000000
0x7fffffffe870:    0x0000000000000000    0x00005555555551ba
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe878`. The processor calculates 0x7fffffffe878 − 24 = 0x7fffffffe860 and puts the result into `rsp`. It makes room on the stack: 24 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe860`. `rip` was `0x555555555175` and is now `0x555555555179`. The instruction is 4 bytes long (`48 83 ec 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 8 of 62, line 68: `mov rdx, rdi`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x555555555179 <Start_Thread.Start_Thread_Push_Registers+4>:    mov    rdx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
* rdx 0x555555555160     93824992235872         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x55555555517c     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x0000000000000000
0x7fffffffe870:    0x0000000000000000    0x00005555555551ba
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rdx`. The number is `0x555555555160`. Before, `rdx` held `0x7fffffffe9d8`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x7fffffffe9d8` and is now `0x555555555160`. `rip` was `0x555555555179` and is now `0x55555555517c`. The instruction is 3 bytes long (`48 89 fa`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 62, line 69: `mov rcx, rsi`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x55555555517c <Start_Thread.Start_Thread_Push_Registers+7>:    mov    rcx,rsi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x55555555517f     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x0000000000000000
0x7fffffffe870:    0x0000000000000000    0x00005555555551ba
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsi` into `rcx`. The number is `0`. Before, `rcx` held `0x555555557db0`. That old number is gone now. `rsi` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x555555557db0` and is now `0x0`. `rip` was `0x55555555517c` and is now `0x55555555517f`. The instruction is 3 bytes long (`48 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 62, line 70: `mov rdi, rsp`

*place 1: room for the name*

```text
(gdb) x/i $rip
=> 0x55555555517f <Start_Thread.Start_Thread_Push_Registers+10>:    mov    rdi,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe860     140737488349280        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555555182     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x0000000000000000
0x7fffffffe870:    0x0000000000000000    0x00005555555551ba
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rdi`. The number is `0x7fffffffe860`. Before, `rdi` held `0x555555555160`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x555555555160` and is now `0x7fffffffe860`. `rip` was `0x55555555517f` and is now `0x555555555182`. The instruction is 3 bytes long (`48 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 62, line 71: `xor esi, esi`

*place 2: nothing special*

```text
(gdb) x/i $rip
=> 0x555555555182 <Start_Thread.Start_Thread_Push_Registers+13>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe860     140737488349280        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555555184     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x0000000000000000
0x7fffffffe870:    0x0000000000000000    0x00005555555551ba
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555182` and is now `0x555555555184`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 62, line 72: `call pthread_create wrt ..plt`

*ask Linux*

```text
(gdb) x/i $rip
=> 0x555555555184 <Start_Thread.Start_Thread_Push_Registers+15>:    call   0x555555555040 <pthread_create@plt>
(gdb) nexti
[New Thread 0x7ffff7bff6c0 (LWP 89142)]
(gdb) info registers
* rax 0x0                0                    * r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x0                0                    * r10 0x8                8                      ss     0x2b               43
* rcx 0x7ffff7ca4768     140737350616936      * r11 0x246              582                    ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x7fffffffe778     140737488349048        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe780     140737488349056        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555555189     <Start_Thread.Start…   gs_base 0x0                0
* r8  0x7ffff7bff6c0     140737349940928      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe870:    0x0000000000000000    0x00005555555551ba
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x35    0xfd    0x01    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_create wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rcx` was `0x0` and is now `0x7ffff7ca4768`. `rdx` was `0x555555555160` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe778`. `rdi` was `0x7fffffffe860` and is now `0x7fffffffe780`. `r8` was `0x7ffff7e12680` and is now `0x7ffff7bff6c0`. `r9` was `0x7ffff7e13fa0` and is now `0x7fffffffe777`. `r10` was `0x0` and is now `0x8`. `r11` was `0x203` and is now `0x246`. `rip` was `0x555555555184` and is now `0x555555555189`. The instruction is 5 bytes long (`e8 b7 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 62, line 73: `mov rax, [rsp]`

*load the name*

```text
(gdb) x/i $rip
=> 0x555555555189 <Start_Thread.Start_Thread_Push_Registers+20>:    mov    rax,QWORD PTR [rsp]
(gdb) x/8xb 0x7fffffffe860
0x7fffffffe860:    0xc0    0xf6    0xbf    0xf7    0xff    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x0                0                      r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe778     140737488349048        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe780     140737488349056        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x55555555518d     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe870:    0x0000000000000000    0x00005555555551ba
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x7fffffffe860
0x7fffffffe860:    0xc0    0xf6    0xbf    0xf7    0xff    0x7f    0x00    0x00
(gdb) x/22xb 0x555555558010
0x555555558010:    0x7a    0x66    0x02    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds `0x7fffffffe860`. That is the address: `0x7fffffffe860`. It copies 8 bytes from the memory at `[rsp]` into `rax`. The number is `0x7ffff7bff6c0`. Before, `rax` held `0`. That old number is gone now. The memory at `[rsp]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x7ffff7bff6c0`. `rip` was `0x555555555189` and is now `0x55555555518d`. The instruction is 4 bytes long (`48 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe860`: `c0 f6 bf f7 ff 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ffff7bff6c0`.

#### Step 14 of 62, line 75: `add rsp, 24`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555518d <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x0                0                      r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe778     140737488349048        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe780     140737488349056        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x555555555191     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00005555555551ba    0x0000000000000000
0x7fffffffe888:    0x00007fffffffe9c8    0x0000000000000000
0x7fffffffe898:    0x00007ffff7c2a601    0x00007fffffffe980
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0xc8    0xcb    0x05    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe860`. The processor calculates 0x7fffffffe860 + 24 = 0x7fffffffe878 and puts the result into `rsp`. It gives 24 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe860` and is now `0x7fffffffe878`. `rip` was `0x55555555518d` and is now `0x555555555191`. The instruction is 4 bytes long (`48 83 c4 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 15 of 62, line 76: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555191 <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x0                0                      r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe778     140737488349048        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe780     140737488349056        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551ba     <main+24>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x62    0xb8    0x06    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ba`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe880`. `rip` was `0x555555555191` and is now `0x5555555551ba`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe878`. There stood `ba 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 16 of 62, line 111: `mov rbx, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x5555555551ba <main+24>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe777     140737488349047        cs     0x33               51
* rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe778     140737488349048        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe780     140737488349056        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551bd     <main+27>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x62    0xb8    0x06    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x7ffff7bff6c0`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x7ffff7bff6c0`. `rip` was `0x5555555551ba` and is now `0x5555555551bd`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 62, line 112: `lea rdi, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x5555555551bd <main+27>:    lea    rdi,[rip+0xffffffffffffff9c]        # 0x555555555160 <Work.Work_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe778     140737488349048        r13 0x1                1                      fs     0x0                0
* rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551c4     <main+34>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x3b    0x25    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555160` goes into `rdi`.
- **Registers:**  `rdi` was `0x7fffffffe780` and is now `0x555555555160`. `rip` was `0x5555555551bd` and is now `0x5555555551c4`. The instruction is 7 bytes long (`48 8d 3d 9c ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 62, line 113: `mov esi, 1`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x5555555551c4 <main+34>:    mov    esi,0x1
(gdb) stepi
[Thread 0x7ffff7bff6c0 (LWP 89142) exited]
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551c9     <main+39>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe778` (with a sign that is -6280). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe778` and is now `0x1`. `rip` was `0x5555555551c4` and is now `0x5555555551c9`. The instruction is 5 bytes long (`be 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 62, line 114: `call Start_Thread`

*start the second one*

```text
(gdb) x/i $rip
=> 0x5555555551c9 <main+39>:    call   0x555555555175 <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x555555555175     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00005555555551ce    0x0000000000000000
0x7fffffffe888:    0x00007fffffffe9c8    0x0000000000000000
0x7fffffffe898:    0x00007ffff7c2a601    0x00007fffffffe980
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ce`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe880` and is now `0x7fffffffe878`. `rip` was `0x5555555551c9` and is now `0x555555555175`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe878`, holds `ce 51 55 55 55 55 00 00`. As a number that is `0x5555555551ce`.

#### Step 20 of 62, line 67: `sub rsp, 24`

*room for the name of the thread*

```text
(gdb) x/i $rip
=> 0x555555555175 <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555555179     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe870:    0x0000000000000000    0x00005555555551ce
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe878`. The processor calculates 0x7fffffffe878 − 24 = 0x7fffffffe860 and puts the result into `rsp`. It makes room on the stack: 24 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe860`. `rip` was `0x555555555175` and is now `0x555555555179`. The instruction is 4 bytes long (`48 83 ec 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 21 of 62, line 68: `mov rdx, rdi`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x555555555179 <Start_Thread.Start_Thread_Push_Registers+4>:    mov    rdx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
* rdx 0x555555555160     93824992235872         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x55555555517c     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe870:    0x0000000000000000    0x00005555555551ce
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rdx`. The number is `0x555555555160`. Before, `rdx` held `0`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0x555555555160`. `rip` was `0x555555555179` and is now `0x55555555517c`. The instruction is 3 bytes long (`48 89 fa`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 62, line 69: `mov rcx, rsi`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x55555555517c <Start_Thread.Start_Thread_Push_Registers+7>:    mov    rcx,rsi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
* rcx 0x1                1                      r11 0x246              582                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x55555555517f     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe870:    0x0000000000000000    0x00005555555551ce
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsi` into `rcx`. The number is `1`. Before, `rcx` held `0x7ffff7ca4768`. That old number is gone now. `rsi` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffff7ca4768` and is now `0x1`. `rip` was `0x55555555517c` and is now `0x55555555517f`. The instruction is 3 bytes long (`48 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 62, line 70: `mov rdi, rsp`

*place 1: room for the name*

```text
(gdb) x/i $rip
=> 0x55555555517f <Start_Thread.Start_Thread_Push_Registers+10>:    mov    rdi,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x1                1                      r11 0x246              582                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe860     140737488349280        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555555182     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe870:    0x0000000000000000    0x00005555555551ce
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rdi`. The number is `0x7fffffffe860`. Before, `rdi` held `0x555555555160`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x555555555160` and is now `0x7fffffffe860`. `rip` was `0x55555555517f` and is now `0x555555555182`. The instruction is 3 bytes long (`48 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 62, line 71: `xor esi, esi`

*place 2: nothing special*

```text
(gdb) x/i $rip
=> 0x555555555182 <Start_Thread.Start_Thread_Push_Registers+13>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x1                1                      r11 0x246              582                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe860     140737488349280        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555555184     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe870:    0x0000000000000000    0x00005555555551ce
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `1`.
- **Registers:**  `rsi` was `0x1` and is now `0x0`. `rip` was `0x555555555182` and is now `0x555555555184`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 62, line 72: `call pthread_create wrt ..plt`

*ask Linux*

```text
(gdb) x/i $rip
=> 0x555555555184 <Start_Thread.Start_Thread_Push_Registers+15>:    call   0x555555555040 <pthread_create@plt>
(gdb) nexti
[New Thread 0x7ffff73fe6c0 (LWP 89145)]
(gdb) info registers
* rax 0x0                0                      r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
* rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x7fffffffe778     140737488349048        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe780     140737488349056        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555555189     <Start_Thread.Start…   gs_base 0x0                0
* r8  0x7ffff73fe6c0     140737341548224      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x00007ffff73fe6c0    0x0000000000000000
0x7fffffffe870:    0x0000000000000000    0x00005555555551ce
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0xa6    0xeb    0x12    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_create wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7bff6c0` and is now `0x0`. `rcx` was `0x1` and is now `0x7ffff7ca4768`. `rdx` was `0x555555555160` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe778`. `rdi` was `0x7fffffffe860` and is now `0x7fffffffe780`. `r8` was `0x7ffff7bff6c0` and is now `0x7ffff73fe6c0`. `rip` was `0x555555555184` and is now `0x555555555189`. The instruction is 5 bytes long (`e8 b7 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 62, line 73: `mov rax, [rsp]`

*load the name*

```text
(gdb) x/i $rip
=> 0x555555555189 <Start_Thread.Start_Thread_Push_Registers+20>:    mov    rax,QWORD PTR [rsp]
(gdb) x/8xb 0x7fffffffe860
0x7fffffffe860:    0xc0    0xe6    0x3f    0xf7    0xff    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe778     140737488349048        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe780     140737488349056        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x55555555518d     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x00007ffff73fe6c0    0x0000000000000000
0x7fffffffe870:    0x0000000000000000    0x00005555555551ce
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x7fffffffe860
0x7fffffffe860:    0xc0    0xe6    0x3f    0xf7    0xff    0x7f    0x00    0x00
(gdb) x/22xb 0x555555558010
0x555555558010:    0xa6    0xeb    0x12    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds `0x7fffffffe860`. That is the address: `0x7fffffffe860`. It copies 8 bytes from the memory at `[rsp]` into `rax`. The number is `0x7ffff73fe6c0`. Before, `rax` held `0`. That old number is gone now. The memory at `[rsp]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x7ffff73fe6c0`. `rip` was `0x555555555189` and is now `0x55555555518d`. The instruction is 4 bytes long (`48 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe860`: `c0 e6 3f f7 ff 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ffff73fe6c0`.

#### Step 27 of 62, line 75: `add rsp, 24`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555518d <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe778     140737488349048        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe780     140737488349056        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x555555555191     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00005555555551ce    0x0000000000000000
0x7fffffffe888:    0x00007fffffffe9c8    0x0000000000000000
0x7fffffffe898:    0x00007ffff7c2a601    0x00007fffffffe980
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x7a    0x2c    0x15    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe860`. The processor calculates 0x7fffffffe860 + 24 = 0x7fffffffe878 and puts the result into `rsp`. It gives 24 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe860` and is now `0x7fffffffe878`. `rip` was `0x55555555518d` and is now `0x555555555191`. The instruction is 4 bytes long (`48 83 c4 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 62, line 76: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555191 <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe778     140737488349048        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe780     140737488349056        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551ce     <main+44>           gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x7a    0x2c    0x15    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ce`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe880`. `rip` was `0x555555555191` and is now `0x5555555551ce`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe878`. There stood `ce 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 29 of 62, line 115: `mov r12, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main+44>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                    * r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe778     140737488349048        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe780     140737488349056        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551d1     <main+47>           gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x7a    0x2c    0x15    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x7ffff73fe6c0`. Before, `r12` held `0x7fffffffe9c8`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7fffffffe9c8` and is now `0x7ffff73fe6c0`. `rip` was `0x5555555551ce` and is now `0x5555555551d1`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 62, line 116: `mov rdi, rbx`

*load the first name*

```text
(gdb) x/i $rip
=> 0x5555555551d1 <main+47>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe778     140737488349048        r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551d4     <main+50>           gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x66    0x4e    0x16    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x7ffff7bff6c0`. Before, `rdi` held `0x7fffffffe780`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffffffe780` and is now `0x7ffff7bff6c0`. `rip` was `0x5555555551d1` and is now `0x5555555551d4`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 62, line 117: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x5555555551d4 <main+50>:    call   0x555555555192 <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe778     140737488349048        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x555555555192     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00005555555551d9    0x0000000000000000
0x7fffffffe888:    0x00007fffffffe9c8    0x0000000000000000
0x7fffffffe898:    0x00007ffff7c2a601    0x00007fffffffe980
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x66    0x4e    0x16    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551d9`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe880` and is now `0x7fffffffe878`. `rip` was `0x5555555551d4` and is now `0x555555555192`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe878`, holds `d9 51 55 55 55 55 00 00`. As a number that is `0x5555555551d9`.

#### Step 32 of 62, line 88: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555192 <Wait_For.Wait_For_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe778     140737488349048        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555196     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00005555555551d9
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
(gdb) x/22xb 0x555555558010
0x555555558010:    0xe6    0x70    0x17    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe878`. The processor calculates 0x7fffffffe878 − 8 = 0x7fffffffe870 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe870`. `rip` was `0x555555555192` and is now `0x555555555196`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 33 of 62, line 89: `xor esi, esi`

*we don't need its answer*

```text
(gdb) x/i $rip
=> 0x555555555196 <Wait_For.Wait_For_Push_Registers+4>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe777     140737488349047        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555198     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00005555555551d9
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
(gdb) x/22xb 0x555555558010
0x555555558010:    0xc2    0x20    0x18    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `0xffffe778` (with a sign that is -6280).
- **Registers:**  `rsi` was `0x7fffffffe778` and is now `0x0`. `rip` was `0x555555555196` and is now `0x555555555198`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 62, line 90: `call pthread_join wrt ..plt`

*wait*

```text
(gdb) x/i $rip
=> 0x555555555198 <Wait_For.Wait_For_Push_Registers+6>:    call   0x555555555050 <pthread_join@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555519d
(gdb) continue
(gdb) info registers
* rax 0x0                0                    * r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
* rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
* rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x55555555519d     <Wait_For.Wait_For_…   gs_base 0x0                0
* r8  0x7ffff7bff980     140737349941632      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00005555555551d9
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
(gdb) x/22xb 0x555555558010
0x555555558010:    0x6c    0x5e    0x18    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_join wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff73fe6c0` and is now `0x0`. `rcx` was `0x7ffff7ca4768` and is now `0x7ffff7ffd000`. `rdx` was `0x0` and is now `0x7ffff7bff6c0`. `rsi` was `0x0` and is now `0x7ffff7ffd820`. `rdi` was `0x7ffff7bff6c0` and is now `0x2800000`. `r8` was `0x7ffff73fe6c0` and is now `0x7ffff7bff980`. `r9` was `0x7fffffffe777` and is now `0x7ffff7ffcac0`. `rip` was `0x555555555198` and is now `0x55555555519d`. The instruction is 5 bytes long (`e8 b3 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 62, line 92: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555519d <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x5555555551a1     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00005555555551d9    0x0000000000000000
0x7fffffffe888:    0x00007fffffffe9c8    0x0000000000000000
0x7fffffffe898:    0x00007ffff7c2a601    0x00007fffffffe980
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x6c    0x5e    0x18    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe870`. The processor calculates 0x7fffffffe870 + 8 = 0x7fffffffe878 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe870` and is now `0x7fffffffe878`. `rip` was `0x55555555519d` and is now `0x5555555551a1`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 36 of 62, line 93: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Wait_For.Wait_For_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551d9     <main+55>           gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x60    0x6f    0x18    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551d9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe880`. `rip` was `0x5555555551a1` and is now `0x5555555551d9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe878`. There stood `d9 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 37 of 62, line 118: `mov rdi, r12`

*load the second name*

```text
(gdb) x/i $rip
=> 0x5555555551d9 <main+55>:    mov    rdi,r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551dc     <main+58>           gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0xc1    0x35    0x1a    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `r12` into `rdi`. The number is `0x7ffff73fe6c0`. Before, `rdi` held `0x2800000`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x2800000` and is now `0x7ffff73fe6c0`. `rip` was `0x5555555551d9` and is now `0x5555555551dc`. The instruction is 3 bytes long (`4c 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 62, line 119: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x5555555551dc <main+58>:    call   0x555555555192 <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x555555555192     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00005555555551e1    0x0000000000000000
0x7fffffffe888:    0x00007fffffffe9c8    0x0000000000000000
0x7fffffffe898:    0x00007ffff7c2a601    0x00007fffffffe980
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0xe1    0x73    0x1a    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551e1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe880` and is now `0x7fffffffe878`. `rip` was `0x5555555551dc` and is now `0x555555555192`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe878`, holds `e1 51 55 55 55 55 00 00`. As a number that is `0x5555555551e1`.

#### Step 39 of 62, line 88: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555192 <Wait_For.Wait_For_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555196     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00005555555551e1
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
(gdb) x/22xb 0x555555558010
0x555555558010:    0xe1    0x73    0x1a    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe878`. The processor calculates 0x7fffffffe878 − 8 = 0x7fffffffe870 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe870`. `rip` was `0x555555555192` and is now `0x555555555196`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 40 of 62, line 89: `xor esi, esi`

*we don't need its answer*

```text
(gdb) x/i $rip
=> 0x555555555196 <Wait_For.Wait_For_Push_Registers+4>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555198     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00005555555551e1
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
(gdb) x/22xb 0x555555558010
0x555555558010:    0xe1    0x73    0x1a    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `0xf7ffd820` (with a sign that is -134227936).
- **Registers:**  `rsi` was `0x7ffff7ffd820` and is now `0x0`. `rip` was `0x555555555196` and is now `0x555555555198`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 62, line 90: `call pthread_join wrt ..plt`

*wait*

```text
(gdb) x/i $rip
=> 0x555555555198 <Wait_For.Wait_For_Push_Registers+6>:    call   0x555555555050 <pthread_join@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x55555555519d
(gdb) continue
[Thread 0x7ffff73fe6c0 (LWP 89145) exited]
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928      * r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312      * r11 0x7ffff7fa3740     140737353758528        ds     0x0                0
* rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x55555555519d     <Wait_For.Wait_For_…   gs_base 0x0                0
* r8  0x7ffff73fe980     140737341548928      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00005555555551e1
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_join wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdx` was `0x7ffff7bff6c0` and is now `0x7ffff73fe6c0`. `rsi` was `0x0` and is now `0x7ffff7ffd820`. `rdi` was `0x7ffff73fe6c0` and is now `0x2800000`. `r8` was `0x7ffff7bff980` and is now `0x7ffff73fe980`. `r10` was `0x8` and is now `0x0`. `r11` was `0x246` and is now `0x7ffff7fa3740`. `rip` was `0x555555555198` and is now `0x55555555519d`. The instruction is 5 bytes long (`e8 b3 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 62, line 92: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555519d <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x7ffff7fa3740     140737353758528        ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x5555555551a1     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00005555555551e1    0x0000000000000000
0x7fffffffe888:    0x00007fffffffe9c8    0x0000000000000000
0x7fffffffe898:    0x00007ffff7c2a601    0x00007fffffffe980
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe870`. The processor calculates 0x7fffffffe870 + 8 = 0x7fffffffe878 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe870` and is now `0x7fffffffe878`. `rip` was `0x55555555519d` and is now `0x5555555551a1`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 43 of 62, line 93: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Wait_For.Wait_For_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x7ffff7fa3740     140737353758528        ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551e1     <main+63>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551e1`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe880`. `rip` was `0x5555555551a1` and is now `0x5555555551e1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe878`. There stood `e1 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 62, line 120: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551e1 <main+63>:    lea    rdi,[rip+0x2e2c]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x7ffff7fa3740     140737353758528        ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551e8     <main+70>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x2800000` and is now `0x555555558014`. `rip` was `0x5555555551e1` and is now `0x5555555551e8`. The instruction is 7 bytes long (`48 8d 3d 2c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 62, line 121: `mov esi, [Counter]`

*load the counter*

```text
(gdb) x/i $rip
=> 0x5555555551e8 <main+70>:    mov    esi,DWORD PTR [rip+0x2e22]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x7ffff7fa3740     140737353758528        ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551ee     <main+76>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/4xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Counter`. It copies 4 bytes from the memory at `[Counter]` into `esi`. The number is 2000000 (in hex `0x1e8480`). Before, `esi` held `0xf7ffd820`. That old number is gone now. The memory at `[Counter]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7ffff7ffd820` and is now `0x1e8480`. `rip` was `0x5555555551e8` and is now `0x5555555551ee`. The instruction is 6 bytes long (`8b 35 22 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Counter`): `80 84 1e 00`. The lowest byte stands first. Reading does not change them. As a number that is 2000000 (in hex `0x1e8480`).

#### Step 46 of 62, line 122: `mov edx, 2*ROUNDS`

*load the right number*

```text
(gdb) x/i $rip
=> 0x5555555551ee <main+76>:    mov    edx,0x1e8480
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x7ffff7fa3740     140737353758528        ds     0x0                0
* rdx 0x1e8480           2000000                r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551f3     <main+81>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 2000000 (in hex `0x1e8480`) into `edx`. That fills 4 bytes. Before, `edx` held `0xf73fe6c0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7ffff73fe6c0` and is now `0x1e8480`. `rip` was `0x5555555551ee` and is now `0x5555555551f3`. The instruction is 5 bytes long (`ba 80 84 1e 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 62, line 123: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551f3 <main+81>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x7ffff7fa3740     140737353758528        ds     0x0                0
  rdx 0x1e8480           2000000                r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551f5     <main+83>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x5555555551f3` and is now `0x5555555551f5`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 62, line 124: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551f5 <main+83>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x5555555551fa
(gdb) continue
(gdb) info registers
* rax 0x1b               27                   * r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928      * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x7fffffffe6d0     140737488348880        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551fa     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x1b               27                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 27 (in hex `0x1b`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1b`. `rcx` was `0x7ffff7ffd000` and is now `0x0`. `rdx` was `0x1e8480` and is now `0x0`. `rsi` was `0x1e8480` and is now `0x7fffffffe6d0`. `rdi` was `0x555555558014` and is now `0x7fffffffe680`. `r8` was `0x7ffff73fe980` and is now `0x1b`. `r9` was `0x7ffff7ffcac0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x7ffff7fa3740` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551f5` and is now `0x5555555551fa`. The instruction is 5 bytes long (`e8 36 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 62, line 126: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551fa <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe6d0     140737488348880        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551fc     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1b               27                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 27 (in hex `0x1b`).
- **Registers:**  `rax` was `0x1b` and is now `0x0`. `rip` was `0x5555555551fa` and is now `0x5555555551fc`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 62, line 127: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551fc <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe6d0     140737488348880        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe888     0x7fffffffe888       * rip    0x555555555200     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1b               27                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe888:    0x00007fffffffe9c8    0x0000000000000000
0x7fffffffe898:    0x00007ffff7c2a601    0x00007fffffffe980
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001f7fc0000
0x7fffffffe8b8:    0x00005555555551a2    0x00007fffffffe900
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe880`. The processor calculates 0x7fffffffe880 + 8 = 0x7fffffffe888 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe880` and is now `0x7fffffffe888`. `rip` was `0x5555555551fc` and is now `0x555555555200`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 62, line 128: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555200 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6d0     140737488348880        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555555202     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1b               27                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
0x7fffffffe8c0:    0x00007fffffffe900    0x00007ffff7fe2d46
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe9c8`. Then `rsp` becomes 8 larger: `0x7fffffffe888` becomes `0x7fffffffe890`.
- **Registers:**  `rsp` was `0x7fffffffe888` and is now `0x7fffffffe890`. `r12` was `0x7ffff73fe6c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555200` and is now `0x555555555202`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe888`. There stood `c8 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 62, line 129: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555202 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6d0     140737488348880        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555203     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1b               27                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x00007ffff7c2a601    0x00007fffffffe980
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001f7fc0000
0x7fffffffe8b8:    0x00005555555551a2    0x00007fffffffe900
0x7fffffffe8c8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe890` becomes `0x7fffffffe898`.
- **Registers:**  `rbx` was `0x7ffff7bff6c0` and is now `0x0`. `rsp` was `0x7fffffffe890` and is now `0x7fffffffe898`. `rip` was `0x555555555202` and is now `0x555555555203`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe890`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 53 of 62, line 130: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555203 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6d0     140737488348880        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x1b               27                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x00007fffffffe980    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001f7fc0000    0x00005555555551a2
0x7fffffffe8c0:    0x00007fffffffe900    0x00007ffff7fe2d46
0x7fffffffe8d0:    0x0000000000000000    0xab9310fcc4e0e4d4
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe8a0`. `rip` was `0x555555555203` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe898`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**Once more from the start.** Some lines run only when somebody else calls them, for example the system. Start the program again, and answer `y` if `gdb` asks. It stops at `main`. Then let it run to such a line:

```bash
(gdb) run
(gdb) tbreak *main-66
(gdb) continue
```

#### Step 54 of 62, line 48: `mov r10d, ROUNDS`

*load the rounds*

```text
(gdb) x/i $rip
=> 0x555555555160 <Work.Work_Start>:    mov    r10d,0xf4240
(gdb) stepi
[New Thread 0x7ffff73fe6c0 (LWP 89159)]
(gdb) info registers
  rax 0x555555555160     93824992235872         r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928      * r10 0xf4240            1000000                ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe670     140737488348784        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe777     140737488349047        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555166     <Work.Work_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/22xb 0x555555558010
0x555555558010:    0xca    0x52    0x02    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 1000000 (in hex `0xf4240`) into `r10d`. That fills 4 bytes. Before, `r10d` held `8`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x8` and is now `0xf4240`. `rip` was `0x555555555160` and is now `0x555555555166`. The instruction is 6 bytes long (`41 ba 40 42 0f 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 62, line 50: `lock inc dword [Counter]`

*add 1 in one single step*

```text
(gdb) x/i $rip
=> 0x555555555166 <Work.Work_Next>:    lock inc DWORD PTR [rip+0x2ea3]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xca    0x52    0x02    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555555160     93824992235872         r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0xf4240            1000000                ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe670     140737488348784        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe777     140737488349047        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x55555555516d     <Work.Work_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/4xb 0x555555558010
0x555555558010:    0x14    0xd2    0x02    0x00
(gdb) x/22xb 0x555555558010
0x555555558010:    0x14    0xd2    0x02    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Counter`. `lock` keeps all other threads away from this place in memory for one instruction. The memory at `[Counter]` held 152266 (in hex `0x252ca`), and now it holds 184852 (in hex `0x2d214`).
- **Registers:**  `rip` was `0x555555555166` and is now `0x55555555516d`. The instruction is 7 bytes long (`f0 ff 05 a3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** Changed: `PF` was 1 and is now 0, `ZF` was 1 and is now 0. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Counter`) were `ca 52 02 00` and are now `14 d2 02 00`. The lowest byte stands first. As a number that is 184852 (in hex `0x2d214`).

#### Step 56 of 62, line 51: `dec r10d`

*one round less*

```text
(gdb) x/i $rip
=> 0x55555555516d <Work.Work_Next+7>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x555555555160     93824992235872         r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928      * r10 0xf423f            999999                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe670     140737488348784        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe777     140737488349047        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555170     <Work.Work_Next+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/22xb 0x555555558010
0x555555558010:    0xb1    0x42    0x03    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 1000000 (in hex `0xf4240`). `dec` subtracts 1, and now it holds 999999 (in hex `0xf423f`).
- **Registers:**  `r10` was `0xf4240` and is now `0xf423f`. `rip` was `0x55555555516d` and is now `0x555555555170`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 62, line 52: `jnz .Work_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555170 <Work.Work_Next+10>:    jne    0x555555555166 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555555160     93824992235872         r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0xf423f            999999                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe670     140737488348784        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe777     140737488349047        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555166     <Work.Work_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/22xb 0x555555558010
0x555555558010:    0x46    0x83    0x03    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Work_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555170` and is now `0x555555555166`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 62, line 50: `lock inc dword [Counter]`

*add 1 in one single step*

```text
(gdb) x/i $rip
=> 0x555555555166 <Work.Work_Next>:    lock inc DWORD PTR [rip+0x2ea3]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x46    0x83    0x03    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555555160     93824992235872         r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0xf423f            999999                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe670     140737488348784        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe777     140737488349047        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x55555555516d     <Work.Work_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/4xb 0x555555558010
0x555555558010:    0x1e    0x11    0x05    0x00
(gdb) x/22xb 0x555555558010
0x555555558010:    0x1e    0x11    0x05    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Counter`. `lock` keeps all other threads away from this place in memory for one instruction. The memory at `[Counter]` held 230214 (in hex `0x38346`), and now it holds 332062 (in hex `0x5111e`).
- **Registers:**  `rip` was `0x555555555166` and is now `0x55555555516d`. The instruction is 7 bytes long (`f0 ff 05 a3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** Changed: `PF` was 1 and is now 0. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Counter`) were `46 83 03 00` and are now `1e 11 05 00`. The lowest byte stands first. As a number that is 332062 (in hex `0x5111e`).

#### Step 59 of 62, line 51: `dec r10d`

*one round less*

```text
(gdb) x/i $rip
=> 0x55555555516d <Work.Work_Next+7>:    dec    r10d
(gdb) stepi
[Thread 0x7ffff73fe6c0 (LWP 89159) exited]
(gdb) info registers
  rax 0x555555555160     93824992235872         r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928      * r10 0xf423e            999998                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe670     140737488348784        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe777     140737488349047        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555170     <Work.Work_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/22xb 0x555555558010
0x555555558010:    0x42    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 999999 (in hex `0xf423f`). `dec` subtracts 1, and now it holds 999998 (in hex `0xf423e`).
- **Registers:**  `r10` was `0xf423f` and is now `0xf423e`. `rip` was `0x55555555516d` and is now `0x555555555170`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 62, line 52: `jnz .Work_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555170 <Work.Work_Next+10>:    jne    0x555555555166 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555555160     93824992235872         r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0xf423e            999998                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe670     140737488348784        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe777     140737488349047        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555166     <Work.Work_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/22xb 0x555555558010
0x555555558010:    0x42    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Work_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555170` and is now `0x555555555166`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main-48
(gdb) continue
```

#### Step 61 of 62, line 53: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555172 <Work.Work_Next+12>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe670     140737488348784        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe777     140737488349047        fs_base 0x7ffff7bff6c0     140737349940928
  rsp 0x7ffff7bfee98     0x7ffff7bfee98       * rip    0x555555555174     <Work.Work_Next+14>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfee98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff7bfeea8:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff7bfeec8:    0x0000000000000000    0x0000000000000021
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55555160`.
- **Registers:**  `rax` was `0x555555555160` and is now `0x0`. `rip` was `0x555555555172` and is now `0x555555555174`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 62, line 54: `ret`

*the thread ends here*

```text
(gdb) x/i $rip
=> 0x555555555174 <Work.Work_Next+14>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7bfee24     140737349938724        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff7bff6c0     140737349940928        es     0x0                0
  rsi 0x7ffff7bfffb0     140737349943216        r13 0x7fffffffe670     140737488348784        fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7bffce4     140737349942500        gs     0x0                0
  rbp 0x7ffff7bfef70     0x7ffff7bfef70         r15 0x7fffffffe777     140737488349047        fs_base 0x7ffff7bff6c0     140737349940928
* rsp 0x7ffff7bfeea0     0x7ffff7bfeea0       * rip    0x7ffff7ca3f1a     <start_thread+762>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff7bfeea0:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeeb0:    0x0000000000000000    0x0000000000000000
0x7ffff7bfeec0:    0xffffffffffffff40    0x0000000000000000
0x7ffff7bfeed0:    0x0000000000000021    0x00007ffff7bff6c0
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7ca3f1a`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7ffff7bfee98` and is now `0x7ffff7bfeea0`. `rip` was `0x555555555174` and is now `0x7ffff7ca3f1a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7ffff7bfee98`. There stood `1a 3f ca f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `lost.asm`: the source code

```nasm
;
; FILE: lost.asm
;
; DESCRIPTION:
; Two threads count, and some steps get lost.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern pthread_create                                           ; starts a thread
extern pthread_join                                             ; waits for a thread

global main                                                     ; let the linker see main

ROUNDS                        equ 1000000                       ; how often each thread counts

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Counter:
  dd        0                                                   ; both threads count here
Text:
  db        "counted %d of %d", 10, 0                           ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds 1 to the counter a million times.
;
; @details Loading, adding and storing are three steps.
;
; @param   rdi  a number that it does not need
; @retval  eax  0
;
Work:
.Work_Start:
  mov       r10d, ROUNDS                                        ; load the rounds
.Work_Next:
  mov       eax, [Counter]                                      ; load the counter
  inc       eax                                                 ; add 1
  mov       [Counter], eax                                      ; store the counter
  dec       r10d                                                ; one round less
  jnz       .Work_Next                                          ; repeat for all
  xor       eax, eax                                            ; load 0, all is well
  ret                                                           ; the thread ends here

;
; @brief   Starts a function as a thread of its own.
;
; @details It returns at once. Both run at the same time now.
;
; @param   rdi  address of the function
; @param   rsi  a number for it
; @retval  rax  name of the thread
;
Start_Thread:
.Start_Thread_Push_Registers:
  sub       rsp, 24                                             ; room for the name of the thread
  mov       rdx, rdi                                            ; place 3: the function
  mov       rcx, rsi                                            ; place 4: the number for it
  mov       rdi, rsp                                            ; place 1: room for the name
  xor       esi, esi                                            ; place 2: nothing special
  call      pthread_create wrt ..plt                            ; ask Linux
  mov       rax, [rsp]                                          ; load the name
.Start_Thread_Pop_Registers:
  add       rsp, 24                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Waits until a thread is at its end.
;
; @details While it waits, it needs no time of the processor.
;
; @param   rdi  name of the thread
; @retval  None
;
Wait_For:
.Wait_For_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  xor       esi, esi                                            ; we don't need its answer
  call      pthread_join wrt ..plt                              ; wait
.Wait_For_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Lets two threads count to the same place.
;
; @details The result is different each time.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Work]                                         ; load address of the function
  mov       esi, 0                                              ; load the number for it
  call      Start_Thread                                        ; start the first one
  mov       rbx, rax                                            ; keep its name
  lea       rdi, [Work]                                         ; load address of the function
  mov       esi, 1                                              ; load the number for it
  call      Start_Thread                                        ; start the second one
  mov       r12, rax                                            ; keep its name
  mov       rdi, rbx                                            ; load the first name
  call      Wait_For                                            ; wait for its end
  mov       rdi, r12                                            ; load the second name
  call      Wait_For                                            ; wait for its end
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [Counter]                                      ; load the counter
  mov       edx, 2*ROUNDS                                       ; load the right number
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
| 15       | `extern pthread_create`                                   | `pthread_create` is not in this file. The linker finds it in a library. |
| 16       | `extern pthread_join`                                     | `pthread_join` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `ROUNDS equ 1000000`                                      | It gives a number a name: `ROUNDS` means `1000000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Counter:`                                                | A name for the memory that follows. In the code, `Counter` is the address of its first byte, and `[Counter]` is what lies there. |
| 28       | `dd 0`                                                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 29       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 30       | `db "counted %d of %d", 10, 0`                            | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 36       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 46       | `Work:`                                                   | The function `Work` begins here. What it does: Adds 1 to the counter a million times. |
| 47       | `.Work_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Start`. |
| 48       | `mov r10d, ROUNDS`                                        | It puts the number `ROUNDS` (that is 1000000) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 49       | `.Work_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Next`. |
| 50       | `mov eax, [Counter]`                                      | It goes to the memory at the place that is called `Counter`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 51       | `inc eax`                                                 | It adds 1 to `eax` (4 bytes). Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 52       | `mov [Counter], eax`                                      | It copies the number in `eax` into the memory at the place that is called `Counter` (4 bytes). The old number there is gone. No flag changes. |
| 53       | `dec r10d`                                                | It subtracts 1 from `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 54       | `jnz .Work_Next`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Work_Next`. If no, it simply goes on with the next line. |
| 55       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 56       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 67       | `Start_Thread:`                                           | The function `Start_Thread` begins here. What it does: Starts a function as a thread of its own. |
| 68       | `.Start_Thread_Push_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Push_Registers`. |
| 69       | `sub rsp, 24`                                             | It makes `rsp` 24 smaller. That takes 24 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 70       | `mov rdx, rdi`                                            | It copies the number in `rdi` into `rdx`. `rdi` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 71       | `mov rcx, rsi`                                            | It copies the number in `rsi` into `rcx`. `rsi` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 72       | `mov rdi, rsp`                                            | It copies the number in `rsp` into `rdi`. `rsp` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 73       | `xor esi, esi`                                            | It compares `esi` with itself, bit by bit. Equal bits give 0, so `esi` becomes 0. This is the short way to write 0 into a register. Writing to `esi` sets the upper half of `rsi` to 0. ZF becomes 1. |
| 74       | `call pthread_create wrt ..plt`                           | It calls the function `pthread_create`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `pthread_create`. When `pthread_create` is done, its `ret` comes back to the next line. What `pthread_create` does: starts a thread. The words `wrt ..plt` let the linker find it in a library. |
| 75       | `mov rax, [rsp]`                                          | It goes to the memory at the address in `rsp`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 76       | `.Start_Thread_Pop_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Pop_Registers`. |
| 77       | `add rsp, 24`                                             | It adds 24 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 78       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 88       | `Wait_For:`                                               | The function `Wait_For` begins here. What it does: Waits until a thread is at its end. |
| 89       | `.Wait_For_Push_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Push_Registers`. |
| 90       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 91       | `xor esi, esi`                                            | It compares `esi` with itself, bit by bit. Equal bits give 0, so `esi` becomes 0. This is the short way to write 0 into a register. Writing to `esi` sets the upper half of `rsi` to 0. ZF becomes 1. |
| 92       | `call pthread_join wrt ..plt`                             | It calls the function `pthread_join`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `pthread_join`. When `pthread_join` is done, its `ret` comes back to the next line. What `pthread_join` does: waits for a thread. The words `wrt ..plt` let the linker find it in a library. |
| 93       | `.Wait_For_Pop_Registers:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Pop_Registers`. |
| 94       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 95       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 105      | `main:`                                                   | The function `main` begins here. What it does: Lets two threads count to the same place. |
| 106      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 107      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 108      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 109      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 110      | `lea rdi, [Work]`                                         | It works out the address of `Work` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 111      | `mov esi, 0`                                              | It puts the number 0 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 112      | `call Start_Thread`                                       | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 113      | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 114      | `lea rdi, [Work]`                                         | It works out the address of `Work` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 115      | `mov esi, 1`                                              | It puts the number 1 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 116      | `call Start_Thread`                                       | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 117      | `mov r12, rax`                                            | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 118      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 119      | `call Wait_For`                                           | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 120      | `mov rdi, r12`                                            | It copies the number in `r12` into `rdi`. `r12` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 121      | `call Wait_For`                                           | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 122      | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 123      | `mov esi, [Counter]`                                      | It goes to the memory at the place that is called `Counter`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 124      | `mov edx, 2*ROUNDS`                                       | It puts the number `2*ROUNDS` into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 125      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 126      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 127      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 128      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 129      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 130      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 131      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 132      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 138      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `lost` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK063
$ nasm -f elf64 lost.asm
$ gcc lost.o -o lost
$ gdb -q ./lost
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00005555555551a9 in main ()
(gdb) x/i $rip
=> 0x5555555551a9 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 63 lost
```

> **This program has more than one thread.** While you do one step, the other thread works, too, and the system decides who comes first. So your steps can come in another order than ours, and a loop that waits can turn more often or less often. That is not a mistake. It is exactly what this lesson is about. Go by the line that `x/i $rip` shows, and find its words in the steps of the book.

#### Step 1 of 66, line 107: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a9 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x5555555551aa     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
0x7fffffffe8b0:    0x00007fffffffe8f0    0x00007ffff7fe2d46
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe888` becomes `0x7fffffffe880`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe888` and is now `0x7fffffffe880`. `rip` was `0x5555555551a9` and is now `0x5555555551aa`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe880`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 66, line 108: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551aa <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x5555555551ac     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
0x7fffffffe8a8:    0x00005555555551a9    0x00007fffffffe8f0
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe880` becomes `0x7fffffffe878`. Then the number `0x7fffffffe9b8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe880` and is now `0x7fffffffe878`. `rip` was `0x5555555551aa` and is now `0x5555555551ac`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe878`, holds `b8 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe9b8`.

#### Step 3 of 66, line 109: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ac <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551b0     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe878`. The processor calculates 0x7fffffffe878 − 8 = 0x7fffffffe870 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe870`. `rip` was `0x5555555551ac` and is now `0x5555555551b0`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 66, line 110: `lea rdi, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <main+7>:    lea    rdi,[rip+0xffffffffffffffa9]        # 0x555555555160 <Work.Work_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
* rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551b7     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555160` goes into `rdi`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555555160`. `rip` was `0x5555555551b0` and is now `0x5555555551b7`. The instruction is 7 bytes long (`48 8d 3d a9 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 66, line 111: `mov esi, 0`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <main+14>:    mov    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551bc     <main+19>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0` into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe9b8` (with a sign that is -5704). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe9b8` and is now `0x0`. `rip` was `0x5555555551b7` and is now `0x5555555551bc`. The instruction is 5 bytes long (`be 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 66, line 112: `call Start_Thread`

*start the first one*

```text
(gdb) x/i $rip
=> 0x5555555551bc <main+19>:    call   0x55555555517c <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x55555555517c     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551c1    0x0000000000000000
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551c1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe870` and is now `0x7fffffffe868`. `rip` was `0x5555555551bc` and is now `0x55555555517c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe868`, holds `c1 51 55 55 55 55 00 00`. As a number that is `0x5555555551c1`.

#### Step 7 of 66, line 69: `sub rsp, 24`

*room for the name of the thread*

```text
(gdb) x/i $rip
=> 0x55555555517c <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555555180     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x0000000000000000
0x7fffffffe860:    0x0000000000000000    0x00005555555551c1
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe868`. The processor calculates 0x7fffffffe868 − 24 = 0x7fffffffe850 and puts the result into `rsp`. It makes room on the stack: 24 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe850`. `rip` was `0x55555555517c` and is now `0x555555555180`. The instruction is 4 bytes long (`48 83 ec 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 8 of 66, line 70: `mov rdx, rdi`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x555555555180 <Start_Thread.Start_Thread_Push_Registers+4>:    mov    rdx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
* rdx 0x555555555160     93824992235872         r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555555183     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x0000000000000000
0x7fffffffe860:    0x0000000000000000    0x00005555555551c1
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rdx`. The number is `0x555555555160`. Before, `rdx` held `0x7fffffffe9c8`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x7fffffffe9c8` and is now `0x555555555160`. `rip` was `0x555555555180` and is now `0x555555555183`. The instruction is 3 bytes long (`48 89 fa`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 66, line 71: `mov rcx, rsi`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x555555555183 <Start_Thread.Start_Thread_Push_Registers+7>:    mov    rcx,rsi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555555186     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x0000000000000000
0x7fffffffe860:    0x0000000000000000    0x00005555555551c1
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsi` into `rcx`. The number is `0`. Before, `rcx` held `0x555555557db0`. That old number is gone now. `rsi` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x555555557db0` and is now `0x0`. `rip` was `0x555555555183` and is now `0x555555555186`. The instruction is 3 bytes long (`48 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 66, line 72: `mov rdi, rsp`

*place 1: room for the name*

```text
(gdb) x/i $rip
=> 0x555555555186 <Start_Thread.Start_Thread_Push_Registers+10>:    mov    rdi,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe850     140737488349264        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555555189     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x0000000000000000
0x7fffffffe860:    0x0000000000000000    0x00005555555551c1
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rdi`. The number is `0x7fffffffe850`. Before, `rdi` held `0x555555555160`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x555555555160` and is now `0x7fffffffe850`. `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`48 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 66, line 73: `xor esi, esi`

*place 2: nothing special*

```text
(gdb) x/i $rip
=> 0x555555555189 <Start_Thread.Start_Thread_Push_Registers+13>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe850     140737488349264        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555518b     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x0000000000000000
0x7fffffffe860:    0x0000000000000000    0x00005555555551c1
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555518b`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 66, line 74: `call pthread_create wrt ..plt`

*ask Linux*

```text
(gdb) x/i $rip
=> 0x55555555518b <Start_Thread.Start_Thread_Push_Registers+15>:    call   0x555555555040 <pthread_create@plt>
(gdb) nexti
[New Thread 0x7ffff7bff6c0 (LWP 89131)]
[Thread 0x7ffff7bff6c0 (LWP 89131) exited]
(gdb) info registers
* rax 0x0                0                    * r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x0                0                    * r10 0x8                8                      ss     0x2b               43
* rcx 0x7ffff7ca4768     140737350616936      * r11 0x246              582                    ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x7fffffffe768     140737488349032        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555555190     <Start_Thread.Start…   gs_base 0x0                0
* r8  0x7ffff7bff6c0     140737349940928      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe860:    0x0000000000000000    0x00005555555551c1
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_create wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rcx` was `0x0` and is now `0x7ffff7ca4768`. `rdx` was `0x555555555160` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe768`. `rdi` was `0x7fffffffe850` and is now `0x7fffffffe770`. `r8` was `0x7ffff7e12680` and is now `0x7ffff7bff6c0`. `r9` was `0x7ffff7e13fa0` and is now `0x7fffffffe767`. `r10` was `0x0` and is now `0x8`. `r11` was `0x203` and is now `0x246`. `rip` was `0x55555555518b` and is now `0x555555555190`. The instruction is 5 bytes long (`e8 b0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 66, line 75: `mov rax, [rsp]`

*load the name*

```text
(gdb) x/i $rip
=> 0x555555555190 <Start_Thread.Start_Thread_Push_Registers+20>:    mov    rax,QWORD PTR [rsp]
(gdb) x/8xb 0x7fffffffe850
0x7fffffffe850:    0xc0    0xf6    0xbf    0xf7    0xff    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x0                0                      r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe768     140737488349032        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555555194     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe860:    0x0000000000000000    0x00005555555551c1
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x7fffffffe850
0x7fffffffe850:    0xc0    0xf6    0xbf    0xf7    0xff    0x7f    0x00    0x00
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds `0x7fffffffe850`. That is the address: `0x7fffffffe850`. It copies 8 bytes from the memory at `[rsp]` into `rax`. The number is `0x7ffff7bff6c0`. Before, `rax` held `0`. That old number is gone now. The memory at `[rsp]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x7ffff7bff6c0`. `rip` was `0x555555555190` and is now `0x555555555194`. The instruction is 4 bytes long (`48 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe850`: `c0 f6 bf f7 ff 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ffff7bff6c0`.

#### Step 14 of 66, line 77: `add rsp, 24`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555194 <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x0                0                      r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe768     140737488349032        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555198     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551c1    0x0000000000000000
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe850`. The processor calculates 0x7fffffffe850 + 24 = 0x7fffffffe868 and puts the result into `rsp`. It gives 24 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe850` and is now `0x7fffffffe868`. `rip` was `0x555555555194` and is now `0x555555555198`. The instruction is 4 bytes long (`48 83 c4 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 15 of 66, line 78: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555198 <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x0                0                      r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe768     140737488349032        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551c1     <main+24>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551c1`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe870`. `rip` was `0x555555555198` and is now `0x5555555551c1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe868`. There stood `c1 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 16 of 66, line 113: `mov rbx, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x5555555551c1 <main+24>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe767     140737488349031        cs     0x33               51
* rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe768     140737488349032        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551c4     <main+27>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x7ffff7bff6c0`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x7ffff7bff6c0`. `rip` was `0x5555555551c1` and is now `0x5555555551c4`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 66, line 114: `lea rdi, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x5555555551c4 <main+27>:    lea    rdi,[rip+0xffffffffffffff95]        # 0x555555555160 <Work.Work_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe768     140737488349032        r13 0x1                1                      fs     0x0                0
* rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551cb     <main+34>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555160` goes into `rdi`.
- **Registers:**  `rdi` was `0x7fffffffe770` and is now `0x555555555160`. `rip` was `0x5555555551c4` and is now `0x5555555551cb`. The instruction is 7 bytes long (`48 8d 3d 95 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 66, line 115: `mov esi, 1`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x5555555551cb <main+34>:    mov    esi,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551d0     <main+39>           gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe768` (with a sign that is -6296). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe768` and is now `0x1`. `rip` was `0x5555555551cb` and is now `0x5555555551d0`. The instruction is 5 bytes long (`be 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 66, line 116: `call Start_Thread`

*start the second one*

```text
(gdb) x/i $rip
=> 0x5555555551d0 <main+39>:    call   0x55555555517c <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x55555555517c     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551d5    0x0000000000000000
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551d5`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe870` and is now `0x7fffffffe868`. `rip` was `0x5555555551d0` and is now `0x55555555517c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe868`, holds `d5 51 55 55 55 55 00 00`. As a number that is `0x5555555551d5`.

#### Step 20 of 66, line 69: `sub rsp, 24`

*room for the name of the thread*

```text
(gdb) x/i $rip
=> 0x55555555517c <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555555180     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe860:    0x0000000000000000    0x00005555555551d5
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe868`. The processor calculates 0x7fffffffe868 − 24 = 0x7fffffffe850 and puts the result into `rsp`. It makes room on the stack: 24 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe850`. `rip` was `0x55555555517c` and is now `0x555555555180`. The instruction is 4 bytes long (`48 83 ec 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 21 of 66, line 70: `mov rdx, rdi`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x555555555180 <Start_Thread.Start_Thread_Push_Registers+4>:    mov    rdx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
* rdx 0x555555555160     93824992235872         r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555555183     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe860:    0x0000000000000000    0x00005555555551d5
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rdx`. The number is `0x555555555160`. Before, `rdx` held `0`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0x555555555160`. `rip` was `0x555555555180` and is now `0x555555555183`. The instruction is 3 bytes long (`48 89 fa`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 66, line 71: `mov rcx, rsi`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x555555555183 <Start_Thread.Start_Thread_Push_Registers+7>:    mov    rcx,rsi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
* rcx 0x1                1                      r11 0x246              582                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555160     93824992235872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555555186     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe860:    0x0000000000000000    0x00005555555551d5
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsi` into `rcx`. The number is `1`. Before, `rcx` held `0x7ffff7ca4768`. That old number is gone now. `rsi` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffff7ca4768` and is now `0x1`. `rip` was `0x555555555183` and is now `0x555555555186`. The instruction is 3 bytes long (`48 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 66, line 72: `mov rdi, rsp`

*place 1: room for the name*

```text
(gdb) x/i $rip
=> 0x555555555186 <Start_Thread.Start_Thread_Push_Registers+10>:    mov    rdi,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x1                1                      r11 0x246              582                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe850     140737488349264        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555555189     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe860:    0x0000000000000000    0x00005555555551d5
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rdi`. The number is `0x7fffffffe850`. Before, `rdi` held `0x555555555160`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x555555555160` and is now `0x7fffffffe850`. `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`48 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 66, line 73: `xor esi, esi`

*place 2: nothing special*

```text
(gdb) x/i $rip
=> 0x555555555189 <Start_Thread.Start_Thread_Push_Registers+13>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7bff6c0     140737349940928        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x1                1                      r11 0x246              582                    ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe850     140737488349264        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555518b     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff7bff6c0     140737349940928      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x00007ffff7bff6c0    0x0000000000000000
0x7fffffffe860:    0x0000000000000000    0x00005555555551d5
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `1`.
- **Registers:**  `rsi` was `0x1` and is now `0x0`. `rip` was `0x555555555189` and is now `0x55555555518b`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 66, line 74: `call pthread_create wrt ..plt`

*ask Linux*

```text
(gdb) x/i $rip
=> 0x55555555518b <Start_Thread.Start_Thread_Push_Registers+15>:    call   0x555555555040 <pthread_create@plt>
(gdb) nexti
[New Thread 0x7ffff73fe6c0 (LWP 89135)]
(gdb) info registers
* rax 0x0                0                      r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
* rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x7fffffffe768     140737488349032        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555555190     <Start_Thread.Start…   gs_base 0x0                0
* r8  0x7ffff73fe6c0     140737341548224      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x00007ffff73fe6c0    0x0000000000000000
0x7fffffffe860:    0x0000000000000000    0x00005555555551d5
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/22xb 0x555555558010
0x555555558010:    0x75    0x4b    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_create wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7bff6c0` and is now `0x0`. `rcx` was `0x1` and is now `0x7ffff7ca4768`. `rdx` was `0x555555555160` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe768`. `rdi` was `0x7fffffffe850` and is now `0x7fffffffe770`. `r8` was `0x7ffff7bff6c0` and is now `0x7ffff73fe6c0`. `rip` was `0x55555555518b` and is now `0x555555555190`. The instruction is 5 bytes long (`e8 b0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 66, line 75: `mov rax, [rsp]`

*load the name*

```text
(gdb) x/i $rip
=> 0x555555555190 <Start_Thread.Start_Thread_Push_Registers+20>:    mov    rax,QWORD PTR [rsp]
(gdb) x/8xb 0x7fffffffe850
0x7fffffffe850:    0xc0    0xe6    0x3f    0xf7    0xff    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe768     140737488349032        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555555194     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x00007ffff73fe6c0    0x0000000000000000
0x7fffffffe860:    0x0000000000000000    0x00005555555551d5
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x7fffffffe850
0x7fffffffe850:    0xc0    0xe6    0x3f    0xf7    0xff    0x7f    0x00    0x00
(gdb) x/22xb 0x555555558010
0x555555558010:    0x75    0x4b    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds `0x7fffffffe850`. That is the address: `0x7fffffffe850`. It copies 8 bytes from the memory at `[rsp]` into `rax`. The number is `0x7ffff73fe6c0`. Before, `rax` held `0`. That old number is gone now. The memory at `[rsp]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x7ffff73fe6c0`. `rip` was `0x555555555190` and is now `0x555555555194`. The instruction is 4 bytes long (`48 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe850`: `c0 e6 3f f7 ff 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ffff73fe6c0`.

#### Step 27 of 66, line 77: `add rsp, 24`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555194 <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x18
(gdb) stepi
[Thread 0x7ffff73fe6c0 (LWP 89135) exited]
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe768     140737488349032        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555198     <Start_Thread.Start…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551d5    0x0000000000000000
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe850`. The processor calculates 0x7fffffffe850 + 24 = 0x7fffffffe868 and puts the result into `rsp`. It gives 24 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe850` and is now `0x7fffffffe868`. `rip` was `0x555555555194` and is now `0x555555555198`. The instruction is 4 bytes long (`48 83 c4 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 66, line 78: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555198 <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe768     140737488349032        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551d5     <main+44>           gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551d5`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe870`. `rip` was `0x555555555198` and is now `0x5555555551d5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe868`. There stood `d5 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 29 of 66, line 117: `mov r12, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x5555555551d5 <main+44>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                    * r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe768     140737488349032        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551d8     <main+47>           gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x7ffff73fe6c0`. Before, `r12` held `0x7fffffffe9b8`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7fffffffe9b8` and is now `0x7ffff73fe6c0`. `rip` was `0x5555555551d5` and is now `0x5555555551d8`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 66, line 118: `mov rdi, rbx`

*load the first name*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <main+47>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe768     140737488349032        r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551db     <main+50>           gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x7ffff7bff6c0`. Before, `rdi` held `0x7fffffffe770`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffffffe770` and is now `0x7ffff7bff6c0`. `rip` was `0x5555555551d8` and is now `0x5555555551db`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 66, line 119: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x5555555551db <main+50>:    call   0x555555555199 <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe768     140737488349032        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555199     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551e0    0x0000000000000000
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551e0`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe870` and is now `0x7fffffffe868`. `rip` was `0x5555555551db` and is now `0x555555555199`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe868`, holds `e0 51 55 55 55 55 00 00`. As a number that is `0x5555555551e0`.

#### Step 32 of 66, line 90: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555199 <Wait_For.Wait_For_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe768     140737488349032        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x55555555519d     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00005555555551e0
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe868`. The processor calculates 0x7fffffffe868 − 8 = 0x7fffffffe860 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe860`. `rip` was `0x555555555199` and is now `0x55555555519d`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 33 of 66, line 91: `xor esi, esi`

*we don't need its answer*

```text
(gdb) x/i $rip
=> 0x55555555519d <Wait_For.Wait_For_Push_Registers+4>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff73fe6c0     140737341548224        r9  0x7fffffffe767     140737488349031        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ca4768     140737350616936        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7bff6c0     140737349940928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x55555555519f     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe6c0     140737341548224      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00005555555551e0
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `0xffffe768` (with a sign that is -6296).
- **Registers:**  `rsi` was `0x7fffffffe768` and is now `0x0`. `rip` was `0x55555555519d` and is now `0x55555555519f`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 66, line 92: `call pthread_join wrt ..plt`

*wait*

```text
(gdb) x/i $rip
=> 0x55555555519f <Wait_For.Wait_For_Push_Registers+6>:    call   0x555555555050 <pthread_join@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551a4
(gdb) continue
(gdb) info registers
* rax 0x0                0                    * r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
* rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
* rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551a4     <Wait_For.Wait_For_…   gs_base 0x0                0
* r8  0x7ffff7bff980     140737349941632      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00005555555551e0
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_join wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff73fe6c0` and is now `0x0`. `rcx` was `0x7ffff7ca4768` and is now `0x7ffff7ffd000`. `rdx` was `0x0` and is now `0x7ffff7bff6c0`. `rsi` was `0x0` and is now `0x7ffff7ffd820`. `rdi` was `0x7ffff7bff6c0` and is now `0x2800000`. `r8` was `0x7ffff73fe6c0` and is now `0x7ffff7bff980`. `r9` was `0x7fffffffe767` and is now `0x7ffff7ffcac0`. `rip` was `0x55555555519f` and is now `0x5555555551a4`. The instruction is 5 bytes long (`e8 ac fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 66, line 94: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x5555555551a8     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551e0    0x0000000000000000
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe860`. The processor calculates 0x7fffffffe860 + 8 = 0x7fffffffe868 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe860` and is now `0x7fffffffe868`. `rip` was `0x5555555551a4` and is now `0x5555555551a8`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 36 of 66, line 95: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Wait_For.Wait_For_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551e0     <main+55>           gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551e0`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe870`. `rip` was `0x5555555551a8` and is now `0x5555555551e0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe868`. There stood `e0 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 37 of 66, line 120: `mov rdi, r12`

*load the second name*

```text
(gdb) x/i $rip
=> 0x5555555551e0 <main+55>:    mov    rdi,r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551e3     <main+58>           gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `r12` into `rdi`. The number is `0x7ffff73fe6c0`. Before, `rdi` held `0x2800000`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x2800000` and is now `0x7ffff73fe6c0`. `rip` was `0x5555555551e0` and is now `0x5555555551e3`. The instruction is 3 bytes long (`4c 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 66, line 121: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x5555555551e3 <main+58>:    call   0x555555555199 <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555199     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551e8    0x0000000000000000
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551e8`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe870` and is now `0x7fffffffe868`. `rip` was `0x5555555551e3` and is now `0x555555555199`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe868`, holds `e8 51 55 55 55 55 00 00`. As a number that is `0x5555555551e8`.

#### Step 39 of 66, line 90: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555199 <Wait_For.Wait_For_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x55555555519d     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00005555555551e8
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe868`. The processor calculates 0x7fffffffe868 − 8 = 0x7fffffffe860 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe860`. `rip` was `0x555555555199` and is now `0x55555555519d`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 40 of 66, line 91: `xor esi, esi`

*we don't need its answer*

```text
(gdb) x/i $rip
=> 0x55555555519d <Wait_For.Wait_For_Push_Registers+4>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bff6c0     140737349940928        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff73fe6c0     140737341548224        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x55555555519f     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff7bff980     140737349941632      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00005555555551e8
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `0xf7ffd820` (with a sign that is -134227936).
- **Registers:**  `rsi` was `0x7ffff7ffd820` and is now `0x0`. `rip` was `0x55555555519d` and is now `0x55555555519f`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 66, line 92: `call pthread_join wrt ..plt`

*wait*

```text
(gdb) x/i $rip
=> 0x55555555519f <Wait_For.Wait_For_Push_Registers+6>:    call   0x555555555050 <pthread_join@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x5555555551a4
(gdb) continue
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
* rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x5555555551a4     <Wait_For.Wait_For_…   gs_base 0x0                0
* r8  0x7ffff73fe980     140737341548928      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00005555555551e8
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `pthread_join wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdx` was `0x7ffff7bff6c0` and is now `0x7ffff73fe6c0`. `rsi` was `0x0` and is now `0x7ffff7ffd820`. `rdi` was `0x7ffff73fe6c0` and is now `0x2800000`. `r8` was `0x7ffff7bff980` and is now `0x7ffff73fe980`. `rip` was `0x55555555519f` and is now `0x5555555551a4`. The instruction is 5 bytes long (`e8 ac fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 66, line 94: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x5555555551a8     <Wait_For.Wait_For_…   gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551e8    0x0000000000000000
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe860`. The processor calculates 0x7fffffffe860 + 8 = 0x7fffffffe868 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe860` and is now `0x7fffffffe868`. `rip` was `0x5555555551a4` and is now `0x5555555551a8`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 43 of 66, line 95: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Wait_For.Wait_For_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
  rdi 0x2800000          41943040               r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551e8     <main+63>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551e8`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe870`. `rip` was `0x5555555551a8` and is now `0x5555555551e8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe868`. There stood `e8 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 66, line 122: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551e8 <main+63>:    lea    rdi,[rip+0x2e25]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff7ffd820     140737354127392        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551ef     <main+70>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x2800000` and is now `0x555555558014`. `rip` was `0x5555555551e8` and is now `0x5555555551ef`. The instruction is 7 bytes long (`48 8d 3d 25 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 66, line 123: `mov esi, [Counter]`

*load the counter*

```text
(gdb) x/i $rip
=> 0x5555555551ef <main+70>:    mov    esi,DWORD PTR [rip+0x2e1b]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff73fe6c0     140737341548224        r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551f5     <main+76>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/4xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Counter`. It copies 4 bytes from the memory at `[Counter]` into `esi`. The number is 2000000 (in hex `0x1e8480`). Before, `esi` held `0xf7ffd820`. That old number is gone now. The memory at `[Counter]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7ffff7ffd820` and is now `0x1e8480`. `rip` was `0x5555555551ef` and is now `0x5555555551f5`. The instruction is 6 bytes long (`8b 35 1b 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Counter`): `80 84 1e 00`. The lowest byte stands first. Reading does not change them. As a number that is 2000000 (in hex `0x1e8480`).

#### Step 46 of 66, line 124: `mov edx, 2*ROUNDS`

*load the right number*

```text
(gdb) x/i $rip
=> 0x5555555551f5 <main+76>:    mov    edx,0x1e8480
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
* rdx 0x1e8480           2000000                r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551fa     <main+81>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 2000000 (in hex `0x1e8480`) into `edx`. That fills 4 bytes. Before, `edx` held `0xf73fe6c0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7ffff73fe6c0` and is now `0x1e8480`. `rip` was `0x5555555551f5` and is now `0x5555555551fa`. The instruction is 5 bytes long (`ba 80 84 1e 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 66, line 125: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551fa <main+81>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7ffcac0     140737354123968        cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x8                8                      ss     0x2b               43
  rcx 0x7ffff7ffd000     140737354125312        r11 0x246              582                    ds     0x0                0
  rdx 0x1e8480           2000000                r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551fc     <main+83>           gs_base 0x0                0
  r8  0x7ffff73fe980     140737341548928      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x5555555551fa` and is now `0x5555555551fc`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 66, line 126: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551fc <main+83>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x555555555201
(gdb) continue
(gdb) info registers
* rax 0x1b               27                   * r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928      * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
* rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe670     140737488348784        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555201     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x1b               27                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 27 (in hex `0x1b`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1b`. `rcx` was `0x7ffff7ffd000` and is now `0x0`. `rdx` was `0x1e8480` and is now `0x0`. `rsi` was `0x1e8480` and is now `0x7fffffffe6c0`. `rdi` was `0x555555558014` and is now `0x7fffffffe670`. `r8` was `0x7ffff73fe980` and is now `0x1b`. `r9` was `0x7ffff7ffcac0` and is now `0x0`. `r10` was `0x8` and is now `0x1010`. `r11` was `0x246` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551fc` and is now `0x555555555201`. The instruction is 5 bytes long (`e8 2f fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 66, line 128: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555201 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe670     140737488348784        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555203     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1b               27                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 27 (in hex `0x1b`).
- **Registers:**  `rax` was `0x1b` and is now `0x0`. `rip` was `0x555555555201` and is now `0x555555555203`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 66, line 129: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555203 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe670     140737488348784        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x555555555207     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1b               27                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
0x7fffffffe8a8:    0x00005555555551a9    0x00007fffffffe8f0
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe870`. The processor calculates 0x7fffffffe870 + 8 = 0x7fffffffe878 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe870` and is now `0x7fffffffe878`. `rip` was `0x555555555203` and is now `0x555555555207`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 66, line 130: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555207 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff7bff6c0     140737349940928        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe670     140737488348784        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555555209     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1b               27                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
0x7fffffffe8b0:    0x00007fffffffe8f0    0x00007ffff7fe2d46
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe9b8`. Then `rsp` becomes 8 larger: `0x7fffffffe878` becomes `0x7fffffffe880`.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe880`. `r12` was `0x7ffff73fe6c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555207` and is now `0x555555555209`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe878`. There stood `b8 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 66, line 131: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555209 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe670     140737488348784        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe888     0x7fffffffe888       * rip    0x55555555520a     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1b               27                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
0x7fffffffe8a8:    0x00005555555551a9    0x00007fffffffe8f0
0x7fffffffe8b8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe880` becomes `0x7fffffffe888`.
- **Registers:**  `rbx` was `0x7ffff7bff6c0` and is now `0x0`. `rsp` was `0x7fffffffe880` and is now `0x7fffffffe888`. `rip` was `0x555555555209` and is now `0x55555555520a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe880`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 53 of 66, line 132: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555520a <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe670     140737488348784        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x1b               27                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x00005555555551a9
0x7fffffffe8b0:    0x00007fffffffe8f0    0x00007ffff7fe2d46
0x7fffffffe8c0:    0x0000000000000000    0xf2688fb13a8c79af
(gdb) x/22xb 0x555555558010
0x555555558010:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe888` and is now `0x7fffffffe890`. `rip` was `0x55555555520a` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe888`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**Once more from the start.** Some lines run only when somebody else calls them, for example the system. Start the program again, and answer `y` if `gdb` asks. It stops at `main`. Then let it run to such a line:

```bash
(gdb) run
(gdb) tbreak *main-73
(gdb) continue
```

#### Step 54 of 66, line 48: `mov r10d, ROUNDS`

*load the rounds*

```text
(gdb) x/i $rip
=> 0x555555555160 <Work.Work_Start>:    mov    r10d,0xf4240
(gdb) stepi
(gdb) info registers
  rax 0x555555555160     93824992235872         r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224      * r10 0xf4240            1000000                ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe660     140737488348768        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe767     140737488349031        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde98     0x7ffff73fde98       * rip    0x555555555166     <Work.Work_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff73fdec8:    0x0000000000000000    0x0000000000000021
(gdb) x/22xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 1000000 (in hex `0xf4240`) into `r10d`. That fills 4 bytes. Before, `r10d` held `8`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x8` and is now `0xf4240`. `rip` was `0x555555555160` and is now `0x555555555166`. The instruction is 6 bytes long (`41 ba 40 42 0f 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 66, line 50: `mov eax, [Counter]`

*load the counter*

```text
(gdb) x/i $rip
=> 0x555555555166 <Work.Work_Next>:    mov    eax,DWORD PTR [rip+0x2ea4]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x00    0x00    0x00    0x00
(gdb) stepi
[Thread 0x7ffff7bff6c0 (LWP 89140) exited]
(gdb) info registers
* rax 0xce952            846162                 r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0xf4240            1000000                ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe660     140737488348768        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe767     140737488349031        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde98     0x7ffff73fde98       * rip    0x55555555516c     <Work.Work_Next+6>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff73fdec8:    0x0000000000000000    0x0000000000000021
(gdb) x/4xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Counter`. It copies 4 bytes from the memory at `[Counter]` into `eax`. The number is `0`. Before, `eax` held `0x55555160`. That old number is gone now. The memory at `[Counter]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555555160` and is now `0xce952`. `rip` was `0x555555555166` and is now `0x55555555516c`. The instruction is 6 bytes long (`8b 05 a4 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Counter`) were `00 00 00 00` and are now `40 42 0f 00`. The lowest byte stands first. As a number that is 1000000 (in hex `0xf4240`).

#### Step 56 of 66, line 51: `inc eax`

*add 1*

```text
(gdb) x/i $rip
=> 0x55555555516c <Work.Work_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0xce953            846163                 r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0xf4240            1000000                ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe660     140737488348768        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe767     140737488349031        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde98     0x7ffff73fde98       * rip    0x55555555516e     <Work.Work_Next+8>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff73fdec8:    0x0000000000000000    0x0000000000000021
(gdb) x/22xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held 846162 (in hex `0xce952`). `inc` adds 1, and now it holds 846163 (in hex `0xce953`).
- **Registers:**  `rax` was `0xce952` and is now `0xce953`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 66, line 52: `mov [Counter], eax`

*store the counter*

```text
(gdb) x/i $rip
=> 0x55555555516e <Work.Work_Next+8>:    mov    DWORD PTR [rip+0x2e9c],eax        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00
(gdb) stepi
(gdb) info registers
  rax 0xce953            846163                 r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0xf4240            1000000                ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe660     140737488348768        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe767     140737488349031        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde98     0x7ffff73fde98       * rip    0x555555555174     <Work.Work_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff73fdec8:    0x0000000000000000    0x0000000000000021
(gdb) x/4xb 0x555555558010
0x555555558010:    0x53    0xe9    0x0c    0x00
(gdb) x/22xb 0x555555558010
0x555555558010:    0x53    0xe9    0x0c    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Counter`. It copies 4 bytes from `eax` into the memory at `[Counter]`. The number is 846163 (in hex `0xce953`). Before, the memory at `[Counter]` held `0xf4240`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555516e` and is now `0x555555555174`. The instruction is 6 bytes long (`89 05 9c 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Counter`) were `40 42 0f 00` and are now `53 e9 0c 00`. The lowest byte stands first. As a number that is 846163 (in hex `0xce953`).

#### Step 58 of 66, line 53: `dec r10d`

*one round less*

```text
(gdb) x/i $rip
=> 0x555555555174 <Work.Work_Next+14>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0xce953            846163                 r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224      * r10 0xf423f            999999                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe660     140737488348768        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe767     140737488349031        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde98     0x7ffff73fde98       * rip    0x555555555177     <Work.Work_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff73fdec8:    0x0000000000000000    0x0000000000000021
(gdb) x/22xb 0x555555558010
0x555555558010:    0x53    0xe9    0x0c    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 1000000 (in hex `0xf4240`). `dec` subtracts 1, and now it holds 999999 (in hex `0xf423f`).
- **Registers:**  `r10` was `0xf4240` and is now `0xf423f`. `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 66, line 54: `jnz .Work_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555177 <Work.Work_Next+17>:    jne    0x555555555166 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0xce953            846163                 r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0xf423f            999999                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe660     140737488348768        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe767     140737488349031        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde98     0x7ffff73fde98       * rip    0x555555555166     <Work.Work_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff73fdec8:    0x0000000000000000    0x0000000000000021
(gdb) x/22xb 0x555555558010
0x555555558010:    0x53    0xe9    0x0c    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Work_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555177` and is now `0x555555555166`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 66, line 50: `mov eax, [Counter]`

*load the counter*

```text
(gdb) x/i $rip
=> 0x555555555166 <Work.Work_Next>:    mov    eax,DWORD PTR [rip+0x2ea4]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x53    0xe9    0x0c    0x00
(gdb) stepi
(gdb) info registers
  rax 0xce953            846163                 r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0xf423f            999999                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe660     140737488348768        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe767     140737488349031        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde98     0x7ffff73fde98       * rip    0x55555555516c     <Work.Work_Next+6>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff73fdec8:    0x0000000000000000    0x0000000000000021
(gdb) x/4xb 0x555555558010
0x555555558010:    0x53    0xe9    0x0c    0x00
(gdb) x/22xb 0x555555558010
0x555555558010:    0x53    0xe9    0x0c    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Counter`. It copies 4 bytes from the memory at `[Counter]` into `eax`. The number is 846163 (in hex `0xce953`). The same number was already there, so nothing looks different, but the copy did happen. The memory at `[Counter]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555166` and is now `0x55555555516c`. The instruction is 6 bytes long (`8b 05 a4 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Counter`): `53 e9 0c 00`. The lowest byte stands first. Reading does not change them. As a number that is 846163 (in hex `0xce953`).

#### Step 61 of 66, line 51: `inc eax`

*add 1*

```text
(gdb) x/i $rip
=> 0x55555555516c <Work.Work_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0xce954            846164                 r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0xf423f            999999                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe660     140737488348768        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe767     140737488349031        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde98     0x7ffff73fde98       * rip    0x55555555516e     <Work.Work_Next+8>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff73fdec8:    0x0000000000000000    0x0000000000000021
(gdb) x/22xb 0x555555558010
0x555555558010:    0x53    0xe9    0x0c    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held 846163 (in hex `0xce953`). `inc` adds 1, and now it holds 846164 (in hex `0xce954`).
- **Registers:**  `rax` was `0xce953` and is now `0xce954`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 66, line 52: `mov [Counter], eax`

*store the counter*

```text
(gdb) x/i $rip
=> 0x55555555516e <Work.Work_Next+8>:    mov    DWORD PTR [rip+0x2e9c],eax        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x53    0xe9    0x0c    0x00
(gdb) stepi
(gdb) info registers
  rax 0xce954            846164                 r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0xf423f            999999                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe660     140737488348768        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe767     140737488349031        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde98     0x7ffff73fde98       * rip    0x555555555174     <Work.Work_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff73fdec8:    0x0000000000000000    0x0000000000000021
(gdb) x/4xb 0x555555558010
0x555555558010:    0x54    0xe9    0x0c    0x00
(gdb) x/22xb 0x555555558010
0x555555558010:    0x54    0xe9    0x0c    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Counter`. It copies 4 bytes from `eax` into the memory at `[Counter]`. The number is 846164 (in hex `0xce954`). Before, the memory at `[Counter]` held `0xce953`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555516e` and is now `0x555555555174`. The instruction is 6 bytes long (`89 05 9c 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Counter`) were `53 e9 0c 00` and are now `54 e9 0c 00`. The lowest byte stands first. As a number that is 846164 (in hex `0xce954`).

#### Step 63 of 66, line 53: `dec r10d`

*one round less*

```text
(gdb) x/i $rip
=> 0x555555555174 <Work.Work_Next+14>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0xce954            846164                 r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224      * r10 0xf423e            999998                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe660     140737488348768        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe767     140737488349031        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde98     0x7ffff73fde98       * rip    0x555555555177     <Work.Work_Next+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff73fdec8:    0x0000000000000000    0x0000000000000021
(gdb) x/22xb 0x555555558010
0x555555558010:    0x54    0xe9    0x0c    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 999999 (in hex `0xf423f`). `dec` subtracts 1, and now it holds 999998 (in hex `0xf423e`).
- **Registers:**  `r10` was `0xf423f` and is now `0xf423e`. `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 66, line 54: `jnz .Work_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555177 <Work.Work_Next+17>:    jne    0x555555555166 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0xce954            846164                 r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0xf423e            999998                 ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe660     140737488348768        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe767     140737488349031        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde98     0x7ffff73fde98       * rip    0x555555555166     <Work.Work_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff73fdec8:    0x0000000000000000    0x0000000000000021
(gdb) x/22xb 0x555555558010
0x555555558010:    0x54    0xe9    0x0c    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Work_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555177` and is now `0x555555555166`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main-48
(gdb) continue
```

#### Step 65 of 66, line 55: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555179 <Work.Work_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe660     140737488348768        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe767     140737488349031        fs_base 0x7ffff73fe6c0     140737341548224
  rsp 0x7ffff73fde98     0x7ffff73fde98       * rip    0x55555555517b     <Work.Work_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fde98:    0x00007ffff7ca3f1a    0x0000000000000000
0x7ffff73fdea8:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb8:    0x0000000000000000    0xffffffffffffff40
0x7ffff73fdec8:    0x0000000000000000    0x0000000000000021
(gdb) x/22xb 0x555555558010
0x555555558010:    0x92    0x2b    0x1c    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 1846162 (in hex `0x1c2b92`).
- **Registers:**  `rax` was `0x1c2b92` and is now `0x0`. `rip` was `0x555555555179` and is now `0x55555555517b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 66, line 56: `ret`

*the thread ends here*

```text
(gdb) x/i $rip
=> 0x55555555517b <Work.Work_Next+21>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7ffff73fe6c0     140737341548224        r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca3d7d     140737350614397        r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x7ffff73fe6c0     140737341548224        es     0x0                0
  rsi 0x7ffff73fefb0     140737341550512        r13 0x7fffffffe660     140737488348768        fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff73fece4     140737341549796        gs     0x0                0
  rbp 0x7ffff73fdf70     0x7ffff73fdf70         r15 0x7fffffffe767     140737488349031        fs_base 0x7ffff73fe6c0     140737341548224
* rsp 0x7ffff73fdea0     0x7ffff73fdea0       * rip    0x7ffff7ca3f1a     <start_thread+762>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7ffff73fdea0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdeb0:    0x0000000000000000    0x0000000000000000
0x7ffff73fdec0:    0xffffffffffffff40    0x0000000000000000
0x7ffff73fded0:    0x0000000000000021    0x00007ffff73fe6c0
(gdb) x/22xb 0x555555558010
0x555555558010:    0x92    0x2b    0x1c    0x00    0x63    0x6f    0x75    0x6e
0x555555558018:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x555555558020:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7ca3f1a`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7ffff73fde98` and is now `0x7ffff73fdea0`. `rip` was `0x55555555517b` and is now `0x7ffff7ca3f1a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7ffff73fde98`. There stood `1a 3f ca f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `door.asm`: the source code

```nasm
;
; FILE: door.asm
;
; DESCRIPTION:
; A lock made of one instruction.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern pthread_create                                           ; starts a thread
extern pthread_join                                             ; waits for a thread

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Coins:
  dd        1000000                                             ; coins in the left bag
  dd        0                                                   ; coins in the right bag
Door:
  dd        0                                                   ; 1 while somebody is inside
Text:
  db        "left %d, right %d", 10, 0                          ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Waits until the door is open and closes it behind itself.
;
; @details xchg swaps in one single step, so only one thread can win.
;
; @param   None
; @retval  None
;
Enter_Door:
.Enter_Door_Try:
  mov       eax, 1                                              ; 1 means closed
  xchg      eax, [Door]                                         ; close it, and see how it was
  cmp       eax, 0                                              ; was it open?
  je        .Enter_Door_Done                                    ; yes, we are inside
  pause                                                         ; give the other one some time
  jmp       .Enter_Door_Try                                     ; try again
.Enter_Door_Done:
  ret                                                           ; return to caller

;
; @brief   Opens the door for the next one.
;
; @details Only the one who is inside may call it.
;
; @param   None
; @retval  None
;
Leave_Door:
.Leave_Door_Open:
  mov       dword [Door], 0                                     ; 0 means open
  ret                                                           ; return to caller

;
; @brief   Moves coins until the left bag is empty.
;
; @details Between the door and the end nobody else touches the bags.
;
; @param   rdi  a number that it does not need
; @retval  eax  0
;
Work:
.Work_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.Work_Next:
  call      Enter_Door                                          ; wait until nobody is inside
  mov       r10d, [Coins]                                       ; load the left bag
  cmp       r10d, 0                                             ; is it empty?
  je        .Work_Empty                                         ; yes, stop
  dec       dword [Coins]                                       ; take one coin
  inc       dword [Coins+4]                                     ; put it into the right bag
  call      Leave_Door                                          ; let the others in
  jmp       .Work_Next                                          ; next coin
.Work_Empty:
  call      Leave_Door                                          ; let the others in
  xor       eax, eax                                            ; load 0, all is well
.Work_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Starts a function as a thread of its own.
;
; @details It returns at once. Both run at the same time now.
;
; @param   rdi  address of the function
; @param   rsi  a number for it
; @retval  rax  name of the thread
;
Start_Thread:
.Start_Thread_Push_Registers:
  sub       rsp, 24                                             ; room for the name of the thread
  mov       rdx, rdi                                            ; place 3: the function
  mov       rcx, rsi                                            ; place 4: the number for it
  mov       rdi, rsp                                            ; place 1: room for the name
  xor       esi, esi                                            ; place 2: nothing special
  call      pthread_create wrt ..plt                            ; ask Linux
  mov       rax, [rsp]                                          ; load the name
.Start_Thread_Pop_Registers:
  add       rsp, 24                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Waits until a thread is at its end.
;
; @details While it waits, it needs no time of the processor.
;
; @param   rdi  name of the thread
; @retval  None
;
Wait_For:
.Wait_For_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  xor       esi, esi                                            ; we don't need its answer
  call      pthread_join wrt ..plt                              ; wait
.Wait_For_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Two threads move coins from the left bag to the right one.
;
; @details The sum must always be one million.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Work]                                         ; load address of the function
  mov       esi, 0                                              ; load the number for it
  call      Start_Thread                                        ; start the first one
  mov       rbx, rax                                            ; keep its name
  lea       rdi, [Work]                                         ; load address of the function
  mov       esi, 1                                              ; load the number for it
  call      Start_Thread                                        ; start the second one
  mov       r12, rax                                            ; keep its name
  mov       rdi, rbx                                            ; load the first name
  call      Wait_For                                            ; wait for its end
  mov       rdi, r12                                            ; load the second name
  call      Wait_For                                            ; wait for its end
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [Coins]                                        ; load the left bag
  mov       edx, [Coins+4]                                      ; load the right bag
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
| 15       | `extern pthread_create`                                   | `pthread_create` is not in this file. The linker finds it in a library. |
| 16       | `extern pthread_join`                                     | `pthread_join` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Coins:`                                                  | A name for the memory that follows. In the code, `Coins` is the address of its first byte, and `[Coins]` is what lies there. |
| 26       | `dd 1000000`                                              | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `dd 0`                                                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 28       | `Door:`                                                   | A name for the memory that follows. In the code, `Door` is the address of its first byte, and `[Door]` is what lies there. |
| 29       | `dd 0`                                                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 30       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 31       | `db "left %d, right %d", 10, 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `Enter_Door:`                                             | The function `Enter_Door` begins here. What it does: Waits until the door is open and closes it behind itself. |
| 48       | `.Enter_Door_Try:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Enter_Door_Try`. |
| 49       | `mov eax, 1`                                              | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 50       | `xchg eax, [Door]`                                        | It swaps the number in `eax` with the number in memory at the place that is called `Door`, in one step that no other thread can interrupt. No flag changes. |
| 51       | `cmp eax, 0`                                              | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 52       | `je .Enter_Door_Done`                                     | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Enter_Door_Done`. If no, it simply goes on with the next line. |
| 53       | `pause`                                                   | It tells the processor that this thread is waiting in a loop, so it rests for a moment. Nothing else changes. |
| 54       | `jmp .Enter_Door_Try`                                     | It jumps to `.Enter_Door_Try`, always, without a question. The program goes on there. No flag changes. |
| 55       | `.Enter_Door_Done:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Enter_Door_Done`. |
| 56       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 66       | `Leave_Door:`                                             | The function `Leave_Door` begins here. What it does: Opens the door for the next one. |
| 67       | `.Leave_Door_Open:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Leave_Door_Open`. |
| 68       | `mov dword [Door], 0`                                     | It copies the number 0 into the memory at the place that is called `Door` (4 bytes). The old number there is gone. No flag changes. |
| 69       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 79       | `Work:`                                                   | The function `Work` begins here. What it does: Moves coins until the left bag is empty. |
| 80       | `.Work_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Push_Registers`. |
| 81       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 82       | `.Work_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Next`. |
| 83       | `call Enter_Door`                                         | It calls the function `Enter_Door`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Enter_Door`. When `Enter_Door` is done, its `ret` comes back to the next line. What `Enter_Door` does: Waits until the door is open and closes it behind itself. |
| 84       | `mov r10d, [Coins]`                                       | It goes to the memory at the place that is called `Coins`, reads 4 bytes and copies them into `r10d`. The memory keeps its number. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 85       | `cmp r10d, 0`                                             | It compares the number in `r10d` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 86       | `je .Work_Empty`                                          | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Work_Empty`. If no, it simply goes on with the next line. |
| 87       | `dec dword [Coins]`                                       | It subtracts 1 from the memory at the place that is called `Coins` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 88       | `inc dword [Coins+4]`                                     | It adds 1 to the memory at the address of `Coins` plus 4 (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 89       | `call Leave_Door`                                         | It calls the function `Leave_Door`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Leave_Door`. When `Leave_Door` is done, its `ret` comes back to the next line. What `Leave_Door` does: Opens the door for the next one. |
| 90       | `jmp .Work_Next`                                          | It jumps to `.Work_Next`, always, without a question. The program goes on there. No flag changes. |
| 91       | `.Work_Empty:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Empty`. |
| 92       | `call Leave_Door`                                         | It calls the function `Leave_Door`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Leave_Door`. When `Leave_Door` is done, its `ret` comes back to the next line. What `Leave_Door` does: Opens the door for the next one. |
| 93       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 94       | `.Work_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Pop_Registers`. |
| 95       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 96       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 107      | `Start_Thread:`                                           | The function `Start_Thread` begins here. What it does: Starts a function as a thread of its own. |
| 108      | `.Start_Thread_Push_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Push_Registers`. |
| 109      | `sub rsp, 24`                                             | It makes `rsp` 24 smaller. That takes 24 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 110      | `mov rdx, rdi`                                            | It copies the number in `rdi` into `rdx`. `rdi` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 111      | `mov rcx, rsi`                                            | It copies the number in `rsi` into `rcx`. `rsi` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 112      | `mov rdi, rsp`                                            | It copies the number in `rsp` into `rdi`. `rsp` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 113      | `xor esi, esi`                                            | It compares `esi` with itself, bit by bit. Equal bits give 0, so `esi` becomes 0. This is the short way to write 0 into a register. Writing to `esi` sets the upper half of `rsi` to 0. ZF becomes 1. |
| 114      | `call pthread_create wrt ..plt`                           | It calls the function `pthread_create`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `pthread_create`. When `pthread_create` is done, its `ret` comes back to the next line. What `pthread_create` does: starts a thread. The words `wrt ..plt` let the linker find it in a library. |
| 115      | `mov rax, [rsp]`                                          | It goes to the memory at the address in `rsp`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 116      | `.Start_Thread_Pop_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Pop_Registers`. |
| 117      | `add rsp, 24`                                             | It adds 24 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 118      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 128      | `Wait_For:`                                               | The function `Wait_For` begins here. What it does: Waits until a thread is at its end. |
| 129      | `.Wait_For_Push_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Push_Registers`. |
| 130      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 131      | `xor esi, esi`                                            | It compares `esi` with itself, bit by bit. Equal bits give 0, so `esi` becomes 0. This is the short way to write 0 into a register. Writing to `esi` sets the upper half of `rsi` to 0. ZF becomes 1. |
| 132      | `call pthread_join wrt ..plt`                             | It calls the function `pthread_join`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `pthread_join`. When `pthread_join` is done, its `ret` comes back to the next line. What `pthread_join` does: waits for a thread. The words `wrt ..plt` let the linker find it in a library. |
| 133      | `.Wait_For_Pop_Registers:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Pop_Registers`. |
| 134      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 135      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 145      | `main:`                                                   | The function `main` begins here. What it does: Two threads move coins from the left bag to the right one. |
| 146      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 147      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 148      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 149      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 150      | `lea rdi, [Work]`                                         | It works out the address of `Work` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 151      | `mov esi, 0`                                              | It puts the number 0 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 152      | `call Start_Thread`                                       | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 153      | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 154      | `lea rdi, [Work]`                                         | It works out the address of `Work` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 155      | `mov esi, 1`                                              | It puts the number 1 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 156      | `call Start_Thread`                                       | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 157      | `mov r12, rax`                                            | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 158      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 159      | `call Wait_For`                                           | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 160      | `mov rdi, r12`                                            | It copies the number in `r12` into `rdi`. `r12` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 161      | `call Wait_For`                                           | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 162      | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 163      | `mov esi, [Coins]`                                        | It goes to the memory at the place that is called `Coins`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 164      | `mov edx, [Coins+4]`                                      | It goes to the memory at the address of `Coins` plus 4, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 165      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 166      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 167      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 168      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 169      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 170      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 171      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 172      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 178      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `door` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK063
$ nasm -f elf64 door.asm
$ gcc door.o -o door
$ gdb -q ./door
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00005555555551e2 in main ()
(gdb) x/i $rip
=> 0x5555555551e2 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 63 door
```

> **This program has more than one thread.** While you do one step, the other thread works, too, and the system decides who comes first. So your steps can come in another order than ours, and a loop that waits can turn more often or less often. That is not a mistake. It is exactly what this lesson is about. Go by the line that `x/i $rip` shows, and find its words in the steps of the book.

#### Step 1 of 84, line 147: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551e2 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x5555555551e3     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
0x7fffffffe870:    0x00007fffffffe8b0    0x00007ffff7fe2d46
(gdb) x/31xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe848` becomes `0x7fffffffe840`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe848` and is now `0x7fffffffe840`. `rip` was `0x5555555551e2` and is now `0x5555555551e3`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe840`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 84, line 148: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551e3 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe838     0x7fffffffe838       * rip    0x5555555551e5     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
0x7fffffffe868:    0x00005555555551e2    0x00007fffffffe8b0
(gdb) x/31xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe840` becomes `0x7fffffffe838`. Then the number `0x7fffffffe978` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe840` and is now `0x7fffffffe838`. `rip` was `0x5555555551e3` and is now `0x5555555551e5`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe838`, holds `78 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe978`.

#### Step 3 of 84, line 149: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551e5 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551e9     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe838`. The processor calculates 0x7fffffffe838 − 8 = 0x7fffffffe830 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe838` and is now `0x7fffffffe830`. `rip` was `0x5555555551e5` and is now `0x5555555551e9`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 84, line 150: `lea rdi, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x5555555551e9 <main+7>:    lea    rdi,[rip+0xffffffffffffff90]        # 0x555555555180 <Work.Work_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
* rdi 0x555555555180     93824992235904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551f0     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555180` goes into `rdi`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555555180`. `rip` was `0x5555555551e9` and is now `0x5555555551f0`. The instruction is 7 bytes long (`48 8d 3d 90 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 84, line 151: `mov esi, 0`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x5555555551f0 <main+14>:    mov    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555555180     93824992235904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551f5     <main+19>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x00005555555551e2
(gdb) x/31xb 0x555555558010
0x555555558010:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x555555558018:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x555555558020:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x555555558028:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0` into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe978` (with a sign that is -5768). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe978` and is now `0x0`. `rip` was `0x5555555551f0` and is now `0x5555555551f5`. The instruction is 5 bytes long (`be 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 5 of the 84 steps of `door`.** You find all of them in the extra book [45-threads.pdf](../textbook/steps/45-threads.pdf).

The other steps follow in [Week 64a](../WEEK064/WEEK064a.md).

---

## More Programs

The extra book [45-threads.pdf](../textbook/steps/45-threads.pdf) shows the steps of the other programs of this chapter, too: `broken` (36), `fixed` (36), `loading` (59), `order` (36), `thirds` (90).

[Back to Week 63](WEEK063.md)
