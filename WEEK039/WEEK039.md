# Week 39: The Linux x64 Calling Convention: Alignment, Numbers with a Point and the C Library

***

**LEGAL DISCLAIMER:**
The information, tools, and code provided in this repository and course are strictly for educational, research, and defensive purposes only.

You are explicitly prohibited from using any materials contained herein to access, test, modify, or exploit any device, network, or system that you do not own 100% or for which you do not have explicit, documented, and legally binding authorization to interact with.

By using this repository and course, you acknowledge and agree that:

1. Any illegal, unauthorized, or malicious use of this information is solely your responsibility.
2. The author(s) and contributor(s) of this repository and course shall not be held liable for any damages, legal repercussions, criminal charges, or unauthorized actions resulting from the use, misuse, or abuse of the contents herein.
3. You will comply with all applicable local, state, national, and international laws regarding cybersecurity and computer fraud.

**IF YOU DO NOT AGREE WITH THESE TERMS, DO NOT USE THIS REPOSITORY AND COURSE.**

***

## What You'll Learn This Week

By the end of this tutorial, you will be able to:

- Name the registers for the parameters, in the right order
- Say which registers a function may change, and which not
- Explain every number behind `sub rsp`
- Call any function of the C library

This week belongs to **Chapter 27: The rules for calling Linux** of the [FREE book](https://github.com/mytechnotalent/AFZLE/blob/main/textbook/Assembler-from-Zero-Linux-Edition.pdf). It is the second half of the chapter.

## Review from Week 38

Last week was about *The Linux x64 Calling Convention: Parameters and Registers*. You should be able to explain these sentences in your own words:

- The first six parameters go into `rdi`, `rsi`, `rdx`, `rcx`, `r8` and `r9`
- The result comes back in `rax`
- A function may change `rax`, `rcx`, `rdx`, `rsi`, `rdi` and `r8` to `r11`
- It must give back `rbx`, `rbp` and `r12` to `r15` as they were

---

## Part 1: Rule 3: rsp and the number 16

At every `call` the address in `rsp` must be divisible by 16. We say `rsp` is aligned to 16 bytes. The reason is a family of fast instructions that move 16 bytes at once. Some of them demand an address that can be divided by 16, and end the program if it isn’t. Functions of the library use them for data in their frames. So they must be able to trust `rsp`.

Now count. Before `main` was called, `rsp` was aligned. The `call` pushed 8 bytes for the return address. So at the first line of every function the last hex digit of `rsp` is always 8:

**`WEEK039/align.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "at the start %d, before the call %d", 10, 0        ; line for both

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the lowest four bits of rsp at two places.
;
; @details The call to main has pushed 8 bytes. So 8 is what we find.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  mov       eax, esp                                            ; copy the lower half of rsp
  sub       rsp, 8                                              ; reserve space on the stack
.main_Calculate:
  and       eax, 15                                             ; keep the lowest four bits
  mov       ecx, esp                                            ; copy the lower half of rsp
  and       ecx, 15                                             ; keep the lowest four bits
.main_Show:
  mov       edx, ecx                                            ; load the second number
  mov       esi, eax                                            ; load the first number
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show both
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

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```bash
$ nasm -f elf64 align.asm
$ gcc align.o -o align
$ ./align
at the start 8, before the call 0
```

It is wrong by 8, in every function, always. You have to repair it with your first instructions: **an odd number of 8-byte steps.**

You have to count the `push` lines, too:

| **Registers saved** | **Bytes for them** | **Then**     | **Together with the return address** |
| ------------------- | ------------------ | ------------ | ------------------------------------ |
| 0                   | 0                  | `sub rsp, 8` | 8 + 0 + 8 = 16                       |
| 1                   | 8                  | nothing      | 8 + 8 = 16                           |
| 2                   | 16                 | `sub rsp, 8` | 8 + 16 + 8 = 32                      |
| 3                   | 24                 | nothing      | 8 + 24 = 32                          |

The last column can always be divided by 16. Now you know why some programs in this book have a `sub rsp, 8` that seems to do nothing.

---

## Part 2: Rule 4: how many numbers with a point

Functions like `printf` can get any number of parameters. They want to know in `al` how many of them have a decimal point. We have none, so we write `xor eax, eax` before the `call`. Functions with a fixed number of parameters, such as `putchar`, don’t need that.

> **Look deeper**
>
> Linux also has the red zone. The 128 bytes below `rsp` are safe for a function that calls nobody. It can use them without moving `rsp`. This saves two instructions. We don’t use it, because it is easy to forget when you add a `call` later.

---

## Part 3: More parameters than registers

What if there are more parameters than places? The others go onto the stack, in order, the first of them at the smallest address. Parameter 7 is at `[rsp]`, parameter 8 at `[rsp+8]`, and so on. Each gets 8 bytes, even if it is a small number.

**`WEEK039/many.asm`**

```nasm
.main_Push_Registers:
  sub       rsp, 24                                             ; two places and 8 more
.main_Registers:
  lea       rdi, [Text]                                         ; place 1: the line
  mov       esi, 1                                              ; place 2: first number
  mov       edx, 2                                              ; place 3: second number
  mov       ecx, 3                                              ; place 4: third number
  mov       r8d, 4                                              ; place 5: fourth number
  mov       r9d, 5                                              ; place 6: fifth number
.main_Stack:
  mov       qword [rsp], 6                                      ; place 7: sixth number
  mov       qword [rsp+8], 7                                    ; place 8: seventh number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show all of them
```

**`WEEK039/many.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d %d %d %d %d %d %d", 10, 0                       ; line with seven numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Hands seven numbers to printf.
;
; @details The first ones go into registers, and the last ones onto the stack.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 24                                             ; two places and 8 more
.main_Registers:
  lea       rdi, [Text]                                         ; place 1: the line
  mov       esi, 1                                              ; place 2: first number
  mov       edx, 2                                              ; place 3: second number
  mov       ecx, 3                                              ; place 4: third number
  mov       r8d, 4                                              ; place 5: fourth number
  mov       r9d, 5                                              ; place 6: fifth number
.main_Stack:
  mov       qword [rsp], 6                                      ; place 7: sixth number
  mov       qword [rsp+8], 7                                    ; place 8: seventh number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show all of them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 24                                             ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```bash
$ nasm -f elf64 many.asm
$ gcc many.o -o many
$ ./many
1 2 3 4 5 6 7
```

Seen from inside the function, the return address lies below them. So the function finds parameter 7 at `[rsp+8]` in its first line, not at `[rsp]`.

> **Stop and predict**
>
> A function has the parameters left, top, width, height and color, in this order. Where does the color go?
>
> My answer: \_\_\_\_\_\_\_\_

It is parameter 5. So it lies in `r8d`. You will use exactly such a function in chapter 47: it draws a rectangle.

---

## Part 4: The door to thousands of functions

You can use everything now that follows the contract. That includes the whole C library: hundreds of functions that come with your tools. You need only three things: the name behind `extern`, the parameters in the right places, and a look at what comes back.

| **Function** | **It gets**                       | **It gives back**                     |
| ------------ | --------------------------------- | ------------------------------------- |
| `putchar`    | a letter                          | the same letter                       |
| `puts`       | the address of a text             | writes it with a new line at the end  |
| `strlen`     | the address of a text             | how many letters it has               |
| `toupper`    | a letter                          | the large letter                      |
| `atoi`       | the address of a text with digits | the number                            |
| `getchar`    | nothing                           | the next letter from the keyboard     |
| `malloc`     | a number of bytes                 | the address of new memory on the heap |

**`WEEK039/library.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern atoi                                                     ; turns text into a number
extern printf                                                   ; writes text on the screen
extern strlen                                                   ; counts the letters of a text
extern toupper                                                  ; makes a letter large

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name:
  db        "fightervex", 0                                     ; some text
Digits:
  db        "35", 0                                             ; a number, written as text
Text:
  db        "%d letters, number %d, letter %c", 10, 0           ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calls strlen, atoi and toupper, and shows what they give.
;
; @details rbx, r12 and r13 keep the results over the other calls.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
.main_Length:
  lea       rdi, [Name]                                         ; load address of the text
  call      strlen wrt ..plt                                    ; count its letters
  mov       ebx, eax                                            ; keep the result
.main_Number:
  lea       rdi, [Digits]                                       ; load address of the digits
  call      atoi wrt ..plt                                      ; turn them into a number
  mov       r12d, eax                                           ; keep the result
.main_Letter:
  movzx     edi, byte [Name]                                    ; load the first letter
  call      toupper wrt ..plt                                   ; make it large
  mov       r13d, eax                                           ; keep the result
.main_Show:
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the length
  mov       edx, r12d                                           ; load the number
  mov       ecx, r13d                                           ; load the letter
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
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

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```bash
$ nasm -f elf64 library.asm
$ gcc library.o -o library
$ ./library
10 letters, number 35, letter F
```

A page with this kind of table is called the *documentation* of a library. In the internet you find the documentation of every function above. Search for its name together with the word *cppreference* or *man page*. You will often see it written in C, like this: `int toupper(int c)`. Read it as: it gets one number with 32 bits and gives one back.

---

## Part 5: Who calls main?

`main` is a function. It ends with `ret`, so somebody has called it. Who?

It is a piece of code that the linker has added to your program, the startup code. The system starts it first, at a label called `_start`. It prepares the C library, calls `main` and takes your `eax` when you come back. Then it asks the system to end the process and hands over this number. That is the *exit code* that you have used since chapter 12.

You can live without all of it. A program can talk to the system directly, without a library. You will do that in the next chapter.

---

## Part 6: The code of this lesson

**`WEEK039/library.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern atoi                                                     ; turns text into a number
extern printf                                                   ; writes text on the screen
extern strlen                                                   ; counts the letters of a text
extern toupper                                                  ; makes a letter large

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name:
  db        "fightervex", 0                                     ; some text
Digits:
  db        "35", 0                                             ; a number, written as text
Text:
  db        "%d letters, number %d, letter %c", 10, 0           ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calls strlen, atoi and toupper, and shows what they give.
;
; @details rbx, r12 and r13 keep the results over the other calls.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
.main_Length:
  lea       rdi, [Name]                                         ; load address of the text
  call      strlen wrt ..plt                                    ; count its letters
  mov       ebx, eax                                            ; keep the result
.main_Number:
  lea       rdi, [Digits]                                       ; load address of the digits
  call      atoi wrt ..plt                                      ; turn them into a number
  mov       r12d, eax                                           ; keep the result
.main_Letter:
  movzx     edi, byte [Name]                                    ; load the first letter
  call      toupper wrt ..plt                                   ; make it large
  mov       r13d, eax                                           ; keep the result
.main_Show:
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the length
  mov       edx, r12d                                           ; load the number
  mov       ecx, r13d                                           ; load the letter
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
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

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

Three calls, three results, and each one must survive the next call. So they go to `ebx`, `r12d` and `r13d`. Count the registers: three `push`. The table above tells you what comes next.

> **Try it**
>
> 1. Change the name to your own. How many letters does it have?
> 2. Use `rbx` in a program without saving it. Does it still run? Why is it a mistake anyway?
> 3. Add `strlen` to the program `health` from chapter 22 and show the length of the message, too.

---

## Part 7: Common mistakes

- **A number in a volatile register across a `call`.** Keep it in `rbx`, `r12` to `r15`, or in the frame.
- **`rbx` used but not saved.** You break the promise to your caller, and **their** program fails, not yours.
- **`rsp` not aligned.** The program crashes inside a library function, and only sometimes.
- **The parameters in the wrong order.** Say the places aloud: *di, si, d, c, 8, 9*.

See every line of the programs of this chapter at work in [WEEK039a.md](WEEK039a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Which place?

A function is described like this: `DrawText(text, left, top, size, color)`. The text is an address, and all others are dwords. Fill in where each one goes.

| **Parameter** | **Place** |
| ------------- | --------- |
| text          |           |
| left          |           |
| top           |           |
| size          |           |
| color         |           |

### 2. Safe or not?

You need the number again after a `call`. Can it stay in this register?

| **Register** | **Safe?** |
| ------------ | --------- |
| `eax`        |           |
| `rbx`        |           |
| `r10`        |           |
| `r12`        |           |
| `rsi`        |           |
| `rcx`        |           |

### 3. How many bytes?

A function saves the given number of registers and calls `printf`. What do you write behind `sub rsp`?

| **Saved registers** | **Number behind `sub rsp`** |
| ------------------- | --------------------------- |
| 0                   |                             |
| 1                   |                             |
| 2                   |                             |
| 4                   |                             |
| 5                   |                             |

### 4. Put the lines in order

The function `Minus` subtracts its second parameter from its first one. The program calculates 50 − 8.

```nasm
[  ]  call      Minus
[  ]  ret
[  ]  mov       edi, 50
[  ]  sub       rsp, 8
[  ]  add       rsp, 8
[  ]  mov       esi, 8
```

### 5. Be the repair shop

The program should calculate 40 + 2. It gives 2. `Wipe` is not guilty. Repair `main` and follow the contract, also towards your own caller.

**`WEEK039/broken.asm`**

```nasm
  sub       rsp, 8                                              ; reserve space on the stack
  mov       r10d, 40                                            ; keep the first number
  call      Wipe                                                ; do something else
  mov       eax, r10d                                           ; load the first number
  add       eax, 2                                              ; add the second one
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux
```

### 6. Five numbers

Write a function `Add_Five` that adds its five parameters, and call it with 1, 2, 3, 4 and 5. All five fit into registers here. Write a second version with seven numbers, if you like. Where does the function find the last one?

### 7. Read the documentation

In C there is a function `int isdigit(int c)`. It gives 0 if the letter is not a digit, and another number if it is one. Write a small program `digit.asm` that tests it with `'7'` and `'x'`. It does not have to be 1 for yes. What do you see?

### 8. For the game

Every 2D game has a function that draws a box: `Draw_Box(left, top, width, height)`. We can’t draw yet, so ours describes the box in a line of text. `printf` needs five parameters for that, because the line itself is the first one. So everything moves one place to the right. In which order must you copy the registers, so that you don’t overwrite one that you still need? Write `box.asm`, and draw a player and a wall with it.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZLE/blob/main/textbook/Assembler-from-Zero-Linux-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. Name the registers for the first four parameters.
2. What does volatile mean?
3. A function uses `r12`. What must it do?
4. What is the last hex digit of `rsp` in the first line of a function, and why?
5. What does `xor eax, eax` before `call printf` say?
6. Who calls `main`?
7. *Chapter 26:* How do you keep a number safe without a non-volatile register?
8. *Chapter 25:* What do you write into the comment of a function?
9. *Chapter 21:* Which instruction rounds `rsp` down to a number that can be divided by 16?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK039`. Open the terminal, and go there:

```bash
$ cd ~/AFZLE/WEEK039
```

| Program | What it does |
| --- | --- |
| [align.asm](align.asm) | Looks at the last digit of rsp. |
| [box.asm](box.asm) | Solution: a function that will draw a box one day. *(solution of an exercise)* |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [digit.asm](digit.asm) | Asks the C library if a letter is a digit. *(solution of an exercise)* |
| [five.asm](five.asm) | Solution: a function with five numbers. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [library.asm](library.asm) | Uses three functions of the C library. |
| [many.asm](many.asm) | Calls a function with more numbers than registers. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [wipe.asm](wipe.asm) | Shows which registers survive a call. |

Build a program and run it like this:

```bash
$ nasm -f elf64 align.asm
$ gcc align.o -o align
$ ./align
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK039a.md](WEEK039a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [27-convention.pdf](../textbook/steps/27-convention.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. `rsp` must be divisible by 16 before a `call`.
2. sub `rsp`, 8 makes it right at the beginning of a function.
3. Before `printf`, `al` says how many numbers with a point come along.
4. Parameter seven and more lie on the stack.

---

## Glossary

|                        |                                                              |
| ---------------------- | ------------------------------------------------------------ |
| **calling convention** | The contract about registers and the stack between functions. |
| **volatile**           | A register that every function may change.                   |
| **non-volatile**       | A register that must have its old number after a call.       |
| **aligned**            | At an address that can be divided by a certain number.       |
| **red zone**           | 128 bytes below `rsp` that a function without calls may use. |
| **C library**          | Hundreds of ready functions, such as `printf`.               |
| **startup code**       | The code that runs before `main` and calls it.               |

---

## Additional Resources

- [Slides of this week](WEEK039-SLIDES.pdf)
- [Every step in GDB](WEEK039a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/27-convention.pdf)
- [FREE book: Assembler from Zero (Linux Edition)](https://github.com/mytechnotalent/AFZLE/blob/main/textbook/Assembler-from-Zero-Linux-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 38](../WEEK038/WEEK038.md) | [All weeks](../README.md#syllabus) | [Week 40](../WEEK040/WEEK040.md)
