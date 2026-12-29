# Week 1: Your Workshop: Installing NASM, GCC and an Editor and Running Your First Program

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

- Install an assembler, a linker and an editor
- Use the terminal
- Turn a text file into a program and run it
- Say what each tool does with your file

This week belongs to **Chapter 1: Your workshop** of the [FREE book](https://github.com/mytechnotalent/AFZLE/blob/main/textbook/Assembler-from-Zero-Linux-Edition.pdf).

---

This book teaches you the language of the processor itself. At the end you will have written a 3D game in it, and you will know what every part of your computer does while the game runs. Nothing will be hidden from you.

You don’t need to know anything about programming. You need a computer with Linux, some patience, and the habit of trying things out.

---

## Part 1: How this book works

Every chapter has the same parts. After a few chapters you will know your way around without thinking about it.

|                             |                                                              |
| --------------------------- | ------------------------------------------------------------ |
| **Stop and predict**        | Say what will happen *before* you run the code. This is the best way to learn, even when you are wrong. |
| **Try it**                  | A small job for you at the computer.                         |
| **Watch out**               | A mistake that many people make.                             |
| **Look deeper**             | More detail for the curious.                                 |
| **The code of this lesson** | A real program for every chapter, in its own folder.         |
| **Your turn**               | Exercises, from easy to hard. The last one often belongs to a game. |
| **Review**                  | Questions. Some of them go back to older chapters, because you remember what you use again. |

The answers are at the end of the book.

In the first eleven chapters you build a computer in your head, from a single switch up to a program in memory. The programs in these chapters show each idea at work. You will not understand every line of them yet, and you don’t have to. Run them, look at what they do, and come back later. After chapter 25 you will be able to read all of them.

---

## Part 2: What a program is

A processor understands only numbers. A program is a long row of numbers in a file, and each group of numbers is an order for the processor.

People can’t read that well. So we write short words instead, for example `mov` or `add`. This language is called assembler language, or just assembler. Each line stands for one order.

Three programs help us:

| **Tool** | **What it does**                                             |
| -------- | ------------------------------------------------------------ |
| Editor   | You write your text with it. The text is called source code. |
| NASM     | It is the assembler. It reads your source code and writes the numbers for the processor. |
| Linker   | It puts the numbers of NASM together with other parts and makes a file that Linux can start. |

![Figure](img/WEEK001-FIG01.svg)

*The way of your text to a program.*

The file in the middle is called an object file. It has the numbers already, but some addresses are still open. The linker fills them in. In chapter 46 you will look into all three files, byte by byte.

---

## Part 3: Install the tools

Ask the owner of the computer first, if it isn’t yours. This book uses Ubuntu. Other kinds of Linux work too, but they may have another command to install programs.

### 1. NASM and the linker

Press `Ctrl`, `Alt` and `T` together. A window opens, the terminal. Type this line and press Enter:

```bash
$ sudo apt install nasm gcc gdb
```

`sudo` means that you do this as the owner of the computer, so it asks for your password. You see nothing while you type it, not even stars. That is on purpose.

This book was tested with NASM 3.01 and GCC 15.2 on Ubuntu 26.04.

GCC can translate a language called C. We don’t use that. We only use its linker and a few ready-made functions, such as one that writes text on the screen. `gdb` is a debugger. It shows you what happens inside a program, and you will use it in every chapter.

### 2. An editor

Any editor for plain text works. Ubuntu has one already, it is called Text Editor. Many programmers use Visual Studio Code. You find it in the App Center. Install the extension *x86 assembly syntax* in it, so that instructions get colors.

Do not use a word processor such as LibreOffice Writer. It stores much more than your letters, and NASM can’t read that.

### 3. How does Linux find the tools?

When you type `nasm`, Linux looks for a program with this name. It does not search the whole disk. It only looks into the folders of a list, and this list is called PATH. The folder `/usr/bin` is in the list, and `apt` puts your tools there. So you have nothing to do.

---

## Part 4: The terminal

A terminal is a window in which you talk to the computer with words. It looks old, but it is fast and exact. You know it already: `Ctrl`, `Alt` and `T`.

The terminal always stands in one folder, and your commands work there. These five commands are enough for this book:

| **Command**  | **What it does**                         |
| ------------ | ---------------------------------------- |
| `pwd`        | Shows the folder in which you stand.     |
| `ls`         | Shows the files in it.                   |
| `cd code`    | Goes into the folder `code`.             |
| `cd ..`      | Goes back to the folder above.           |
| `mkdir code` | Makes a new folder with the name `code`. |

In this book a line that you type begins with `$`. Don’t type the `$` itself. Lines without it are the answer of the computer.

Now ask all three tools for their version:

```bash
$ nasm -v
NASM version 3.01
$ gcc --version
gcc (Ubuntu 15.2.0-16ubuntu1) 15.2.0
$ gdb --version
GNU gdb (Ubuntu 17.1-2ubuntu1) 17.1
```

Your numbers may be a little different, and that is fine.

> **Watch out**
>
> If you read *command not found*, the tool is not installed. Do step 1 again, and read what `apt` answers.

---

## Part 5: The code of this lesson

The folder `AFZLE` belongs to this course. It has one folder for every week. Download it once. Type `sudo apt install git`, and then `git clone https://github.com/mytechnotalent/AFZLE.git ~/AFZLE`. Then `~/AFZLE/WEEK001` is the folder of this week. The first program lies in `WEEK001` and has the name `works.asm`. Open it in your editor. This is its source code, the text that a person has written:

**`WEEK001/works.asm`**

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
  db        "The tools work.", 10, 0                            ; the words, a new line, the end

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes one line on the screen.
;
; @details You will understand every line of it soon.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.main_Show:
  lea       rdi, [Text]                                         ; load address of the words
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show them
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

> **Not explained yet**
>
> - `sub`: subtracts (chapter 15)
> - `lea`: calculates an address (chapter 19)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `call`: goes to a function (chapter 25)
> - `add`: adds (chapter 15)
> - `ret`: goes back from a function (chapter 12)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

You can see that it has three columns: on the left the orders, next to them what they work with, and on the right an explanation for people. This book keeps every program in these columns. After some weeks your eye will find each thing without searching.

You are not supposed to understand it yet. But nothing in this book is a secret, so here is what each line does:

Every line in words:

| **Line** | **Code**                                                  | **What it does**                                             |
| -------- | --------------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                             | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "The tools work.", 10, 0`                             | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `main:`                                                   | The function `main` begins here. What it does: Writes one line on the screen. |
| 41       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 42       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 43       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 44       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 45       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 46       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 47       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 48       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 49       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 50       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 56       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

---

## Part 6: Your first run

Now turn this text into a program. Open the terminal and go to the folder of the first lesson:

```bash
$ cd ~/AFZLE/WEEK001
$ ls
```

You see the file `works.asm`. Turn it into a program with three lines:

```bash
$ nasm -f elf64 works.asm
$ gcc works.o -o works
$ ./works
The tools work.
```

If you see this sentence, your workshop is complete. A text file became a program, and the processor ran it.

| **Part of the command** | **What it means**                                            |
| ----------------------- | ------------------------------------------------------------ |
| `-f elf64`              | Make numbers in the form that 64-bit Linux needs. The `f` stands for *format*. |
| `-o works`              | The name of the file that is made. The `o` stands for *output*. |
| `./`                    | Look in this folder. Without it, the terminal only searches the folders of PATH. |

> **Try it**
>
> Open `works.asm` in your editor. Find the words `The tools work.` and write your own sentence between the quotation marks. Save the file, and give the three commands again.

---

## Part 7: Look inside: your first session with gdb

A debugger is a program that runs another program, stops it, and lets you look inside. Ours has the name `gdb`. It has no window and no buttons. You type a line, press Enter, and it answers. Do every step of this section on your computer.

### Go to the folder and build the program

You need a finished program first. Open the terminal and type these lines, one at a time:

```bash
$ cd ~/AFZLE/WEEK001
$ nasm -f elf64 works.asm
$ gcc works.o -o works
```

### Start gdb with your program

```bash
$ gdb -q ./works
Reading symbols from ./works...
This GDB supports auto-downloading debuginfo from the following URLs:
  <https://debuginfod.ubuntu.com>
Enable debuginfod for this session? (y or [n]) n
(No debugging symbols found in ./works)
(gdb) 
```

Ubuntu asks a question here. It could load more information from the internet. You don’t need it, so type `n` and press Enter.

| **Part**  | **What it means**                                            |
| --------- | ------------------------------------------------------------ |
| `gdb`     | Start the debugger.                                          |
| `-q`      | `q` stands for *quiet*. Without it, `gdb` first writes a long text about itself. |
| `./works` | The program that you want to look into. It is loaded, but it does not run yet. |
| `(gdb)`   | This is the **prompt**. It means: `gdb` waits for you. From now on you talk to `gdb`, and not to the terminal. You type only what stands behind it. |

### Stop at the first line of main

```bash
(gdb) set disassembly-flavor intel
(gdb) break *main
Breakpoint 1 at 0x1140
(gdb) run
Starting program: /home/you/WEEK001/works
Breakpoint 1, 0x0000555555555140 in main ()
```

| **You type**                   | **What it does**                                             |
| ------------------------------ | ------------------------------------------------------------ |
| `set disassembly-flavor intel` | `gdb` can write instructions in two ways. This one is ours. You need it once after each start. |
| `break *main`                  | Put a stop sign, a breakpoint, at the first instruction of `main`. The star means: exactly at this address. |
| `run`                          | Start the program. It comes to the stop sign and stands still. **Nothing of `main` has run yet.** |

The address after `run` is another one than before. That is right: the system chooses a new place for the program when it starts. `gdb` may write some more lines about threads, or `Thread 1 hit` in front of `Breakpoint 1`.

### Which instruction comes next?

```bash
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
```

`x` stands for *examine*, `i` for *instruction*, and `rip` is the register that holds the address of the next instruction. The arrow `=>` points at it. Now find the same line in the source code above. It is line 42, `sub rsp, 8`.

### Run one instruction

```bash
(gdb) stepi
0x0000555555555144 in main.main_Show ()
```

`stepi` stands for *step instruction*. The processor has done exactly one line, and it stands still again. `main.main_Show` is the label at which it stands.

### Look at all registers

```bash
(gdb) info registers
rax            0x7ffff7e19de8      140737352146408
rbx            0x0                 0
rcx            0x555555557dc0      93824992247232
rdx            0x7fffffffeb08      140737488349960
rsi            0x7fffffffeaf8      140737488349944
rdi            0x1                 1
rbp            0x7fffffffea70      0x7fffffffea70
rsp            0x7fffffffe9c0      0x7fffffffe9c0
r8             0x7ffff7e12680      140737352115840
r9             0x7ffff7e13fa0      140737352122272
r10            0x0                 0
r11            0x203               515
r12            0x7fffffffeaf8      140737488349944
r13            0x1                 1
r14            0x7ffff7ffd000      140737354125312
r15            0x555555557dc0      93824992247232
rip            0x555555555144      0x555555555144 <main.main_Show>
eflags         0x10206             [ PF IF RF ]
cs             0x33                51
ss             0x2b                43
ds             0x0                 0
es             0x0                 0
fs             0x0                 0
gs             0x0                 0
fs_base        0x7ffff7fa3740      140737353758528
gs_base        0x0                 0
```

Each line is one register, a small box inside the processor. First comes its name, then its number in hex, and then the same number once more, in decimal or as an address. The line `eflags` shows which flags are on. If a long list stops with `--Type <RET> for more`, press Enter.

### Look at the memory

```bash
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

This shows eight numbers of the stack, a part of the memory that every program needs. `8` is how many, `x` means hex, and `g` means 8 bytes each. In front of the colon stands the address of the first number.

### Leave gdb

```bash
(gdb) quit
A debugging session is active.

	Inferior 1 [process 4242] will be killed.

Quit anyway? (y or n) y
```

Now you are back in the terminal.

### The short way

The first lines are the same every time. A helper builds the program, starts `gdb` and types them for you. Go to the folder `~/AFZLE`, and type the number of the week and the name of the program:

```bash
$ cd ~
$ ./step.sh 1 works
```

### How this book shows a step

The black boxes below are these same answers. To save paper, the registers stand in three columns. **Red** numbers have just changed. Addresses such as `0x555555555140` are different on every computer, and that is normal.

---

## Part 8: Common mistakes

| **What you see**              | **What to do**                                               |
| ----------------------------- | ------------------------------------------------------------ |
| Your change does not show up  | Did you save the file? Did you give all three commands, and not only the last one? |
| `unable to open input file`   | You stand in another folder. Type `ls` and look if the file is there. |
| The name ends with `.asm.txt` | The editor added an ending. Give the file its right name.    |

See every line of the programs of this chapter at work in [WEEK001a.md](WEEK001a.md).

---

## Part 9: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Put the steps in order

Write the numbers 1 to 4 in front of the lines.

\_\_\_\_\_\_\_\_ NASM turns the text into numbers

\_\_\_\_\_\_\_\_ You start the program

\_\_\_\_\_\_\_\_ You write the text

\_\_\_\_\_\_\_\_ The linker makes a file that Linux can start

### 2. Who made it?

Three files lie in your folder after you have built `works`. Who made each one, and can you read it in your editor?

| **File**    | **Made by** | **Can you read it?** |
| ----------- | ----------- | -------------------- |
| `works.asm` |             |                      |
| `works.o`   |             |                      |
| `works`     |             |                      |

### 3. Be the repair shop

Each of these commands has one mistake. Find it and write the right command next to it.

`nasm -f elf64 works` \_\_\_\_\_\_\_\_

`gcc works.asm -o works` \_\_\_\_\_\_\_\_

`works` \_\_\_\_\_\_\_\_

### 4. Where am I?

You stand in the folder `~/code`. In it are the folders `01-workshop` and `02-switches`. In which folder do you stand after each command? Do it on paper first, and then in the terminal with `pwd`.

| **Command**      | **Now I am in** |
| ---------------- | --------------- |
| `cd 01-workshop` |                 |
| `cd ..`          |                 |
| `cd 02-switches` |                 |
| `cd ..`          |                 |
| `cd ..`          |                 |

### 5. Write two lines

Copy `works.asm`, and give the copy the name `lines.asm`. In the text, the number 10 behind the quotation marks begins a new line on the screen, and the 0 says that the text ends. Change the program so that it writes two lines. Hint: you need a second `db` below the first one, and only the last one ends with 0.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZLE/blob/main/textbook/Assembler-from-Zero-Linux-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 10: Review

1. What does an assembler do?
2. Which tool makes the file that Linux can start?
3. What is source code?
4. Which command shows the files in a folder?
5. Why do you type `./works` and not only the name?

---

## Part 11: The Programs of This Week

All programs of this chapter lie in the folder `WEEK001`. Open the terminal, and go there:

```bash
$ cd ~/AFZLE/WEEK001
```

| Program | What it does |
| --- | --- |
| [lines.asm](lines.asm) | Solution: writes two lines. *(solution of an exercise)* |
| [works.asm](works.asm) | Shows that all tools work. |

Build a program and run it like this:

```bash
$ nasm -f elf64 lines.asm
$ gcc lines.o -o lines
$ ./lines
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK001a.md](WEEK001a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [01-workshop.pdf](../textbook/steps/01-workshop.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. The assembler turns your text into machine code.
2. The linker turns object files into a program that Linux can start.
3. The editor only changes text, so save before you build.
4. The terminal works in one folder at a time.
5. Every change needs all steps again: assemble, link, run.

---

## Glossary

|                        |                                                              |
| ---------------------- | ------------------------------------------------------------ |
| **assembler language** | A language in which one line stands for one order to the processor. |
| **assembler**          | The program that turns this language into numbers. Ours is NASM. |
| **source code**        | The text that a programmer writes.                           |
| **object file**        | The numbers that NASM makes, before the linker has finished them. |
| **linker**             | The program that makes a finished program from object files. |
| **terminal**           | A window in which you give orders with words.                |
| **PATH**               | The list of folders in which the system searches for programs. |

---

## Additional Resources

- [Slides of this week](WEEK001-SLIDES.pdf)
- [Every step in GDB](WEEK001a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/01-workshop.pdf)
- [FREE book: Assembler from Zero (Linux Edition)](https://github.com/mytechnotalent/AFZLE/blob/main/textbook/Assembler-from-Zero-Linux-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[All weeks](../README.md#syllabus) | [Week 2](../WEEK002/WEEK002.md)
