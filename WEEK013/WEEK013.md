# Week 13: Linux, Memory and Your Program: Kernel, Processes and Virtual Memory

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

By the end of this week and the next one, you will be able to:

- Say what an operating system does and how a program asks it for something
- Turn an address of your program into a real place in memory
- Say what lies in the sections, on the stack and on the heap
- Follow `push`, `pop`, `call` and `ret` in memory

This week belongs to **Chapter 11: Linux, memory and your program** of the [FREE book](https://github.com/mytechnotalent/AFZLE/blob/main/textbook/Assembler-from-Zero-Linux-Edition.pdf). It is the first half of the chapter.

## Review from Week 12

Last week was about *Speed: Caches, Pipelines and Why Memory Is Slow*. You should be able to explain these sentences in your own words:

- Waiting for memory costs far more than calculating
- A cache keeps copies of the bytes that were used last
- Memory moves in cache lines of 64 bytes
- Data that lies next to each other is fast
- Processors guess where a jump goes, and a wrong guess costs time

---

Until now the computer belonged to one program. But on your computer there are hundreds of them at the same time. All of them want memory, the screen and the processor. Somebody has to be in charge. That is the job of the operating system, and yours is Linux.

This is the longest chapter of Part 1. It is also the one that explains most of the strange things that will happen to you later. Take your time. Read it in two or three parts.

---

## Part 1: Two kinds of code

The core of Linux is called the kernel. It is a program, made of the same instructions as yours. But the processor runs it with more rights.

There is a small field of two bits in the processor that says how much the running code may do. It is called the ring. The kernel runs in ring 0. All other programs run in ring 3.

| **What**                              | **Ring 0** | **Ring 3** |
| ------------------------------------- | ---------- | ---------- |
| calculate, jump, use its own memory   | yes        | yes        |
| talk to the disk, keyboard and screen | yes        | no         |
| change who may use which memory       | yes        | no         |
| stop the processor                    | yes        | no         |

Who watches over that? Not another program, because that would be far too slow. The gates of the processor do it, at every single instruction. If code in ring 3 tries a forbidden instruction, the processor does not execute it. It jumps into the kernel, and the kernel ends the program. You have surely seen the message of a program that crashed. This is how it is made.

---

## Part 2: Asking the kernel

But your program does want to write on the screen. It has to ask. There is a special instruction for that, `syscall`. It does three things at once: it changes to ring 0, it keeps the old `rip`, and it jumps to one fixed address that the kernel has chosen. Your program can’t choose where to land, and that is why it is safe. This is a system call.

![Figure](img/WEEK013-FIG01.svg)

*The way of a wish to the kernel.*

On Linux you can write `syscall` yourself. The numbers of the wishes are written down and never change: 1 is *write*, 60 is *exit*. You will do that in chapter 28. Until then we call `printf` from the C library, and that does the `syscall` for us.

---

## Part 3: Programs that share a processor

A program that runs is called a process. You may have eight cores and three hundred processes. How can all of them run?

They take turns. A small clock in the computer interrupts the processor many times in a second. At each interrupt the processor jumps into the kernel, whatever your program was doing. The kernel can then do the following:

1. It writes all registers of the running process into memory: `rax`, `rcx`, all of them, with `rip` and the flags too.
2. It chooses another process.
3. It reads the registers of that process back from memory.
4. It returns, but to the `rip` of the *other* process.

Your process was frozen in the middle and will be woken up a little later, with every bit in its place. It notices nothing. This is called a context switch. It works because the registers and the memory are really everything that a program is.

---

## Part 4: Every program has its own memory

Two programs run. Both write to address `0x20000`. Does one destroy the number of the other one? No, and the reason is one of the best ideas in the history of computers.

**The addresses that your program uses are not the real ones.** Between the program and the memory sits a circuit that translates every address. It is called the MMU, *memory management unit*. The addresses of your program are called virtual, the real ones are called physical.

The memory is translated in pieces of 4,096 bytes, which is `0x1000`. Such a piece is called a page. For each process the kernel keeps a list: this virtual page lies in that physical page.

![Figure](img/WEEK013-FIG02.svg)

*Both programs use the address `0x20000`, but it leads to different places.*

In this picture `0x22000` and `0x23000` lead nowhere. That is normal. Most addresses of a program have no page at all.

This gives us three things for free:

- **Safety.** Your program can’t even name the memory of another one. There is no address for it.
- **Order.** Pages that are spread over the whole real memory look like one long street to the program.
- **Rights.** For each page the list also says: may it be written? May code run in it? Is it only for the kernel?

### The translation, bit by bit

Now we do what the MMU does. Take a real address, one that the program of this chapter showed on my computer: `0x``00005DED56F28150`.

First, the lowest twelve bits. They say which byte of the page we want, because 2<sup>12</sup> = 4,096. They are not translated at all. In hex these are simply the last three digits: `0x``150`.

The other bits are the number of the page. A single list of all possible pages would be gigantic. So the list is divided into four levels, like a book with parts, chapters, sections and pages. Each level takes nine bits:

| **Bits of the address** | **For table**          | **The bits**   | **Number** |
| ----------------------- | ---------------------- | -------------- | ---------- |
| 47 to 39                | level 1                | `010111011`    | 187        |
| 38 to 30                | level 2                | `110110101`    | 437        |
| 29 to 21                | level 3                | `010110111`    | 183        |
| 20 to 12                | level 4                | `100101000`    | 296        |
| 11 to 0                 | none, byte in the page | `000101010000` | 336        |

![Figure](img/WEEK013-FIG03.svg)

*The way through the four tables.*

1. The processor has a register called `cr3`. Only the kernel can change it. It holds the physical address of the first table of this process.
2. The first table has 512 entries, because nine bits can count to 512. The processor reads entry 187. There it finds the physical address of a table of level 2.
3. In that table it reads entry 437, and gets a table of level 3.
4. There it reads entry 183, and gets a table of level 4.
5. There it reads entry 296. This is the physical address of the page itself.
6. In this page it takes byte 336. Done.

An entry has eight bytes, and 512 × 8 = 4,096. So each table fits exactly into one page. That is no accident. (The makers of processors count the levels from the other end, so our level 1 is called level 4 in their books.)

In a context switch the kernel writes another address into `cr3`. With this one instruction the complete memory changes, and we are in another world.

9 + 9 + 9 + 9 + 12 = 48. So an address really uses only 48 of its 64 bits. That is enough for 256 TiB. One half belongs to the programs, the other one to the kernel. Some newer processors have a fifth level.

### The shortcut

Four extra reads for every read? That would be terribly slow. So the processor remembers the last translations in a tiny cache of its own, the TLB. In nearly all cases the answer is there, and the translation costs almost nothing. The program of chapter 10 jumped so far that it needed a new page each time. So it did not only wait for its numbers, but often for the translation too.

### When there is no page

What if the entry in the table is empty? Then the MMU can’t translate. The processor stops the instruction, jumps into the kernel and tells it the address. This is a page fault. Now the kernel looks at its notes. There are two possibilities.

**The address was promised to you.** When you ask for a lot of memory, the kernel often only writes it down and gives you nothing yet. At the first touch it takes a free physical page, fills it with zeros, puts it into the table and lets the same instruction run again. Your program notices nothing. The zeros are important. Otherwise you could read what another program left there, perhaps a password.

**The address was never yours.** Then the kernel ends your program. Linux says *Segmentation fault*. You will see this message more often than you like. It means: your program used an address that has no page, or it was not allowed to do that there.

The first page, at address 0, is always left empty on purpose. 0 is a common wrong address, and in this way it is noticed at once.

---

## Part 5: The Programs of This Week

All programs of this chapter lie in the folder `WEEK013`. Open the terminal, and go there:

```bash
$ cd ~/AFZLE/WEEK013
```

| Program | What it does |
| --- | --- |
| [where.asm](where.asm) | Shows at which addresses the parts of a program lie in memory. |

Build a program and run it like this:

```bash
$ nasm -f elf64 where.asm
$ gcc where.o -o where
$ ./where
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK013a.md](WEEK013a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [11-system.pdf](../textbook/steps/11-system.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. The kernel may do everything, your program may not.
2. A program asks the kernel for a service with a system `call`.
3. Many programs share the processors in small slices of time.
4. Every program has its own virtual memory.

---

## Additional Resources

- [Slides of this week](WEEK013-SLIDES.pdf)
- [Every step in GDB](WEEK013a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/11-system.pdf)
- [FREE book: Assembler from Zero (Linux Edition)](https://github.com/mytechnotalent/AFZLE/blob/main/textbook/Assembler-from-Zero-Linux-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 12](../WEEK012/WEEK012.md) | [All weeks](../README.md#syllabus) | [Week 14](../WEEK014/WEEK014.md)
