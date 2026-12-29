# Week 53a: Every Line and Every Step in GDB

This is the second notebook of [Week 53](WEEK053.md), *Build Your Own Heap: Taking Back, Holes and What Games Do*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 52a](../WEEK052/WEEK052a.md) has stopped. There you also find the source code of `pieces`, and the way into `gdb`.

#### Step 26 of 623, line 161: `jb .Show_Pieces_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555236 <Show_Pieces.Show_Pieces_Next+52>:    jb     0x555555555202 <Show_Pieces.Show_Pieces_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe590     140737488348560        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555238     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555236` and is now `0x555555555238`. The instruction is 2 bytes long (`72 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 623, line 162: `mov edi, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555238 <Show_Pieces.Show_Pieces_Next+54>:    mov    edi,0xa
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe590     140737488348560        r13 0x1                1                      fs     0x0                0
* rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x55555555523d     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe560` (with a sign that is -6816). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe560` and is now `0xa`. `rip` was `0x555555555238` and is now `0x55555555523d`. The instruction is 5 bytes long (`bf 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 623, line 163: `call putchar wrt ..plt`

*end the line*

```text
(gdb) x/i $rip
=> 0x55555555523d <Show_Pieces.Show_Pieces_Next+59>:    call   0x555555555030 <putchar@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555242
(gdb) continue
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0x1010             4112                   ss     0x2b               43
* rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
* rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555242     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000000    0x0000555555555259
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555558130` and is now `0xa`. `rcx` was `0x0` and is now `0x7ffff7e14750`. `rdx` was `0x0` and is now `0x7ffff7e14750`. `rsi` was `0x7fffffffe590` and is now `0x555555559018`. `rdi` was `0xa` and is now `0x7ffff7e13580`. `rip` was `0x55555555523d` and is now `0x555555555242`. The instruction is 5 bytes long (`e8 ee fd ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 623, line 165: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555242 <Show_Pieces.Show_Pieces_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555243     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555259    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe740` becomes `0x7fffffffe748`.
- **Registers:**  `rbx` was `0x555555558130` and is now `0x0`. `rsp` was `0x7fffffffe740` and is now `0x7fffffffe748`. `rip` was `0x555555555242` and is now `0x555555555243`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe740`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 30 of 623, line 166: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555243 <Show_Pieces.Show_Pieces_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe750     0x7fffffffe750       * rip    0x555555555259     <main+21>           gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe780:    0x00007fffffffe860    0x00007fffffffe8a8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555259`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe748` and is now `0x7fffffffe750`. `rip` was `0x555555555243` and is now `0x555555555259`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe748`. There stood `59 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 31 of 623, line 185: `mov edi, 40`

*load the size*

```text
(gdb) x/i $rip
=> 0x555555555259 <main+21>:    mov    edi,0x28
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
* rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe750     0x7fffffffe750       * rip    0x55555555525e     <main+26>           gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe780:    0x00007fffffffe860    0x00007fffffffe8a8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 40 (in hex `0x28`) into `edi`. That fills 4 bytes. Before, `edi` held `0xf7e13580`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x28`. `rip` was `0x555555555259` and is now `0x55555555525e`. The instruction is 5 bytes long (`bf 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 623, line 186: `call Give`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x55555555525e <main+26>:    call   0x555555555167 <Give.Give_Start>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555167     <Give.Give_Start>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555263`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Give`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe750` and is now `0x7fffffffe748`. `rip` was `0x55555555525e` and is now `0x555555555167`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe748`, holds `63 52 55 55 55 55 00 00`. As a number that is `0x555555555263`.

#### Step 33 of 623, line 77: `lea r10d, [rdi+Piece_size+15]`

*add the header and a rest*

```text
(gdb) x/i $rip
=> 0x555555555167 <Give.Give_Start>:    lea    r10d,[rdi+0x1f]
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x47               71                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x55555555516b     <Give.Give_Start+4>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rdi` holds 40 (in hex `0x28`). The result 71 (in hex `0x47`) goes into `r10d`.
- **Registers:**  `r10` was `0x1010` and is now `0x47`. `rip` was `0x555555555167` and is now `0x55555555516b`. The instruction is 4 bytes long (`44 8d 57 1f`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 623, line 78: `and r10d, ~15`

*round to a multiple of 16*

```text
(gdb) x/i $rip
=> 0x55555555516b <Give.Give_Start+4>:    and    r10d,0xfffffff0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x55555555516f     <Give.Give_Start+8>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0100 0111 first1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0100 0000 result = 64`
- **Registers:**  `r10` was `0x47` and is now `0x40`. `rip` was `0x55555555516b` and is now `0x55555555516f`. The instruction is 4 bytes long (`41 83 e2 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 623, line 79: `lea rax, [Block]`

*begin with the first piece*

```text
(gdb) x/i $rip
=> 0x55555555516f <Give.Give_Start+8>:    lea    rax,[rip+0x2eba]        # 0x555555558030
(gdb) stepi
(gdb) info registers
* rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555176     <Give.Give_Start+15>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rax`. This is the address of `Form+32`.
- **Registers:**  `rax` was `0xa` and is now `0x555555558030`. `rip` was `0x55555555516f` and is now `0x555555555176`. The instruction is 7 bytes long (`48 8d 05 ba 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 623, line 80: `lea r11, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x555555555176 <Give.Give_Start+15>:    lea    r11,[rip+0x2fb3]        # 0x555555558130
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240      * r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x55555555517d     <Give.Give_Look>    gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558130` goes into `r11`. This is the address of `Form+288`.
- **Registers:**  `r11` was `0x7ffff7e12ac0` and is now `0x555555558130`. `rip` was `0x555555555176` and is now `0x55555555517d`. The instruction is 7 bytes long (`4c 8d 1d b3 2f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 623, line 82: `cmp qword [rax+Piece.free], 0`

*does somebody use it?*

```text
(gdb) x/i $rip
=> 0x55555555517d <Give.Give_Look>:    cmp    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x555555558038
0x555555558038:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555182     <Give.Give_Look+5>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558038
0x555555558038:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558030`. It calculates `rax+0x8` and gets `0x555555558038`. That is the place that we call `Form+40`. `cmp` compares the memory at `[rax+Piece.free]`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555182`. The instruction is 5 bytes long (`48 83 78 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558038` (`Form+40`): `01 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 38 of 623, line 83: `je .Give_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x555555555182 <Give.Give_Look+5>:    je     0x555555555189 <Give.Give_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555184     <Give.Give_Look+7>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555182` and is now `0x555555555184`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 623, line 84: `cmp [rax+Piece.size], r10`

*is it large enough?*

```text
(gdb) x/i $rip
=> 0x555555555184 <Give.Give_Look+7>:    cmp    QWORD PTR [rax],r10
(gdb) x/8xb 0x555555558030
0x555555558030:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555187     <Give.Give_Look+10>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558030
0x555555558030:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558030`. That is the address: `0x555555558030`. That is the place that we call `Form+32`. `cmp` compares the memory at `[rax+Piece.size]`, which holds 256 (in hex `0x100`), with `r10`, which holds 64 (in hex `0x40`). Secretly it subtracts: 256 − 64 = 192. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555184` and is now `0x555555555187`. The instruction is 3 bytes long (`4c 39 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558030` (`Form+32`): `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

#### Step 40 of 623, line 85: `jae .Give_Found`

*yes, take it*

```text
(gdb) x/i $rip
=> 0x555555555187 <Give.Give_Look+10>:    jae    0x555555555194 <Give.Give_Found>
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555194     <Give.Give_Found>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was above or equal, without a sign? That is so when CF is 0. Right now `CF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Give_Found`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555187` and is now `0x555555555194`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 623, line 93: `mov r11, [rax+Piece.size]`

*load its size*

```text
(gdb) x/i $rip
=> 0x555555555194 <Give.Give_Found>:    mov    r11,QWORD PTR [rax]
(gdb) x/8xb 0x555555558030
0x555555558030:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240      * r11 0x100              256                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555197     <Give.Give_Found+3>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558030
0x555555558030:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558030`. That is the address: `0x555555558030`. That is the place that we call `Form+32`. It copies 8 bytes from the memory at `[rax+Piece.size]` into `r11`. The number is 256 (in hex `0x100`). Before, `r11` held `0x555555558130`. That old number is gone now. The memory at `[rax+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `r11` was `0x555555558130` and is now `0x100`. `rip` was `0x555555555194` and is now `0x555555555197`. The instruction is 3 bytes long (`4c 8b 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558030` (`Form+32`): `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

#### Step 42 of 623, line 94: `sub r11, r10`

*how much is left over?*

```text
(gdb) x/i $rip
=> 0x555555555197 <Give.Give_Found+3>:    sub    r11,r10
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240      * r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x55555555519a     <Give.Give_Found+6>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `r11` held 256 (in hex `0x100`). `r10` holds 64 (in hex `0x40`). The processor calculates 256 − 64 = 192 and puts the result into `r11`.
- **Registers:**  `r11` was `0x100` and is now `0xc0`. `rip` was `0x555555555197` and is now `0x55555555519a`. The instruction is 3 bytes long (`4d 29 d3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 623, line 95: `cmp r11, SMALLEST`

*is it worth a cut?*

```text
(gdb) x/i $rip
=> 0x55555555519a <Give.Give_Found+6>:    cmp    r11,0x20
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x55555555519e     <Give.Give_Found+10>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `r11`, which holds 192 (in hex `0xc0`), with the number 32 (in hex `0x20`). Secretly it subtracts: 192 − 32 = 160. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555519a` and is now `0x55555555519e`. The instruction is 4 bytes long (`49 83 fb 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 623, line 96: `jb .Give_Take`

*no, take all of it*

```text
(gdb) x/i $rip
=> 0x55555555519e <Give.Give_Found+10>:    jb     0x5555555551b0 <Give.Give_Take>
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551a0     <Give.Give_Found+12>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555519e` and is now `0x5555555551a0`. The instruction is 2 bytes long (`72 10`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 623, line 97: `mov [rax+Piece.size], r10`

*the first part is the room*

```text
(gdb) x/i $rip
=> 0x5555555551a0 <Give.Give_Found+12>:    mov    QWORD PTR [rax],r10
(gdb) x/8xb 0x555555558030
0x555555558030:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551a3     <Give.Give_Found+15>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558030
0x555555558030:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558030`. That is the address: `0x555555558030`. That is the place that we call `Form+32`. It copies 8 bytes from `r10` into the memory at `[rax+Piece.size]`. The number is 64 (in hex `0x40`). Before, the memory at `[rax+Piece.size]` held 256 (in hex `0x100`). That old number is gone now. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a0` and is now `0x5555555551a3`. The instruction is 3 bytes long (`4c 89 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558030` (`Form+32`) were `00 01 00 00 00 00 00 00` and are now `40 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 64 (in hex `0x40`).

#### Step 46 of 623, line 98: `mov [rax+r10+Piece.size], r11`

*the second part is a new piece*

```text
(gdb) x/i $rip
=> 0x5555555551a3 <Give.Give_Found+15>:    mov    QWORD PTR [rax+r10*1],r11
(gdb) x/8xb 0x555555558070
0x555555558070:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551a7     <Give.Give_Found+19>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558070
0x555555558070:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558030` and `r10` holds 64 (in hex `0x40`). It calculates `rax+r10` and gets `0x555555558070`. That is the place that we call `Form+96`. It copies 8 bytes from `r11` into the memory at `[rax+r10+Piece.size]`. The number is 192 (in hex `0xc0`). Before, the memory at `[rax+r10+Piece.size]` held `0`. That old number is gone now. `r11` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a3` and is now `0x5555555551a7`. The instruction is 4 bytes long (`4e 89 1c 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558070` (`Form+96`) were `00 00 00 00 00 00 00 00` and are now `c0 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 192 (in hex `0xc0`).

#### Step 47 of 623, line 99: `mov qword [rax+r10+Piece.free], 1`

*nobody uses it*

```text
(gdb) x/i $rip
=> 0x5555555551a7 <Give.Give_Found+19>:    mov    QWORD PTR [rax+r10*1+0x8],0x1
(gdb) x/8xb 0x555555558078
0x555555558078:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551b0     <Give.Give_Take>    gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558078
0x555555558078:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558030` and `r10` holds 64 (in hex `0x40`). It calculates `rax+r10+0x8` and gets `0x555555558078`. That is the place that we call `Form+104`. It puts the number `1` into the memory at `[rax+r10+Piece.free]`. That fills 8 bytes. Before, the memory at `[rax+r10+Piece.free]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x5555555551a7` and is now `0x5555555551b0`. The instruction is 9 bytes long (`4a c7 44 10 08 01 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558078` (`Form+104`) were `00 00 00 00 00 00 00 00` and are now `01 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 48 of 623, line 101: `mov qword [rax+Piece.free], 0`

*the piece is used now*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <Give.Give_Take>:    mov    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x555555558038
0x555555558038:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551b8     <Give.Give_Take+8>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558038
0x555555558038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558030`. It calculates `rax+0x8` and gets `0x555555558038`. That is the place that we call `Form+40`. It puts the number `0` into the memory at `[rax+Piece.free]`. That fills 8 bytes. Before, the memory at `[rax+Piece.free]` held `1`. That old number is gone now.
- **Registers:**  `rip` was `0x5555555551b0` and is now `0x5555555551b8`. The instruction is 8 bytes long (`48 c7 40 08 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558038` (`Form+40`) were `01 00 00 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 49 of 623, line 102: `add rax, Piece_size`

*the room begins behind the header*

```text
(gdb) x/i $rip
=> 0x5555555551b8 <Give.Give_Take+8>:    add    rax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551bc     <Give.Give_Take+12>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555263    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `rax` held `0x555555558030`. The processor calculates 0x555555558030 + 16 = 0x555555558040 and puts the result into `rax`.
- **Registers:**  `rax` was `0x555555558030` and is now `0x555555558040`. `rip` was `0x5555555551b8` and is now `0x5555555551bc`. The instruction is 4 bytes long (`48 83 c0 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 623, line 103: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551bc <Give.Give_Take+12>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe750     0x7fffffffe750       * rip    0x555555555263     <main+31>           gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe780:    0x00007fffffffe860    0x00007fffffffe8a8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555263`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe748` and is now `0x7fffffffe750`. `rip` was `0x5555555551bc` and is now `0x555555555263`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe748`. There stood `63 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 51 of 623, line 187: `mov rbx, rax`

*keep room 0*

```text
(gdb) x/i $rip
=> 0x555555555263 <main+31>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
* rbx 0x555555558040     93824992247872         r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe750     0x7fffffffe750       * rip    0x555555555266     <main+34>           gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe780:    0x00007fffffffe860    0x00007fffffffe8a8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x555555558040`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558040`. `rip` was `0x555555555263` and is now `0x555555555266`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 623, line 188: `call Show_Pieces`

*show all pieces*

```text
(gdb) x/i $rip
=> 0x555555555266 <main+34>:    call   0x5555555551fa <Show_Pieces.Show_Pieces_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551fa     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x000055555555526b    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555526b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Pieces`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe750` and is now `0x7fffffffe748`. `rip` was `0x555555555266` and is now `0x5555555551fa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe748`, holds `6b 52 55 55 55 55 00 00`. As a number that is `0x55555555526b`.

#### Step 53 of 623, line 146: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551fa <Show_Pieces.Show_Pieces_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x5555555551fb     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe748` becomes `0x7fffffffe740`. Then the number `0x555555558040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe748` and is now `0x7fffffffe740`. `rip` was `0x5555555551fa` and is now `0x5555555551fb`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe740`, holds `40 80 55 55 55 55 00 00`. As a number that is `0x555555558040`.

#### Step 54 of 623, line 147: `lea rbx, [Block]`

*begin with the first piece*

```text
(gdb) x/i $rip
=> 0x5555555551fb <Show_Pieces.Show_Pieces_Push_Registers+1>:    lea    rbx,[rip+0x2e2e]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
* rbx 0x555555558030     93824992247856         r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555202     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rbx`. This is the address of `Form+32`.
- **Registers:**  `rbx` was `0x555555558040` and is now `0x555555558030`. `rip` was `0x5555555551fb` and is now `0x555555555202`. The instruction is 7 bytes long (`48 8d 1d 2e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 623, line 149: `mov rsi, [rbx+Piece.size]`

*load the size*

```text
(gdb) x/i $rip
=> 0x555555555202 <Show_Pieces.Show_Pieces_Next>:    mov    rsi,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558030
0x555555558030:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
* rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555205     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558030
0x555555558030:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. That is the address: `0x555555558030`. That is the place that we call `Form+32`. It copies 8 bytes from the memory at `[rbx+Piece.size]` into `rsi`. The number is 64 (in hex `0x40`). Before, `rsi` held `0x555555559018`. That old number is gone now. The memory at `[rbx+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x555555559018` and is now `0x40`. `rip` was `0x555555555202` and is now `0x555555555205`. The instruction is 3 bytes long (`48 8b 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558030` (`Form+32`): `40 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 64 (in hex `0x40`).

#### Step 56 of 623, line 150: `mov eax, '-'`

*expect a free piece*

```text
(gdb) x/i $rip
=> 0x555555555205 <Show_Pieces.Show_Pieces_Next+3>:    mov    eax,0x2d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x55555555520a     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 45 (in hex `0x2d`) into `eax`. That fills 4 bytes. Before, `eax` held `0x55558040`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558040` and is now `0x2d`. `rip` was `0x555555555205` and is now `0x55555555520a`. The instruction is 5 bytes long (`b8 2d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 623, line 151: `mov r10d, '#'`

*and this for a used one*

```text
(gdb) x/i $rip
=> 0x55555555520a <Show_Pieces.Show_Pieces_Next+8>:    mov    r10d,0x23
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856       * r10 0x23               35                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555210     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 35 (in hex `0x23`) into `r10d`. That fills 4 bytes. Before, `r10d` held 64 (in hex `0x40`). That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x40` and is now `0x23`. `rip` was `0x55555555520a` and is now `0x555555555210`. The instruction is 6 bytes long (`41 ba 23 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 623, line 152: `cmp qword [rbx+Piece.free], 0`

*is it used?*

```text
(gdb) x/i $rip
=> 0x555555555210 <Show_Pieces.Show_Pieces_Next+14>:    cmp    QWORD PTR [rbx+0x8],0x0
(gdb) x/8xb 0x555555558038
0x555555558038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555215     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558038
0x555555558038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. It calculates `rbx+0x8` and gets `0x555555558038`. That is the place that we call `Form+40`. `cmp` compares the memory at `[rbx+Piece.free]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555210` and is now `0x555555555215`. The instruction is 5 bytes long (`48 83 7b 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558038` (`Form+40`): `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 59 of 623, line 153: `cmove eax, r10d`

*yes, take the other letter*

```text
(gdb) x/i $rip
=> 0x555555555215 <Show_Pieces.Show_Pieces_Next+19>:    cmove  eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x23               35                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555219     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is yes, so it copies 35 (in hex `0x23`) from `r10d` into `eax`.
- **Registers:**  `rax` was `0x2d` and is now `0x23`. `rip` was `0x555555555215` and is now `0x555555555219`. The instruction is 4 bytes long (`41 0f 44 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 623, line 154: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555219 <Show_Pieces.Show_Pieces_Next+23>:    lea    rdi,[rip+0x2df0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555220     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x28` and is now `0x555555558010`. `rip` was `0x555555555219` and is now `0x555555555220`. The instruction is 7 bytes long (`48 8d 3d f0 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 623, line 155: `mov edx, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555220 <Show_Pieces.Show_Pieces_Next+30>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
* rdx 0x23               35                     r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555222     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 35 (in hex `0x23`). Before, `edx` held `0xf7e14750`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7ffff7e14750` and is now `0x23`. `rip` was `0x555555555220` and is now `0x555555555222`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 623, line 156: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555222 <Show_Pieces.Show_Pieces_Next+32>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0xc0               192                    ds     0x0                0
  rdx 0x23               35                     r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555224     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 35 (in hex `0x23`).
- **Registers:**  `rax` was `0x23` and is now `0x0`. `rip` was `0x555555555222` and is now `0x555555555224`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 623, line 157: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555224 <Show_Pieces.Show_Pieces_Next+34>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856       * r10 0xffffffff         4294967295             ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
* rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555229     <Show_Pieces.Show_P…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x6`. `rcx` was `0x7ffff7e14750` and is now `0x0`. `rdx` was `0x23` and is now `0x0`. `rsi` was `0x40` and is now `0x7fffffffe591`. `rdi` was `0x555555558010` and is now `0x7fffffffe560`. `r8` was `0x7` and is now `0x0`. `r10` was `0x23` and is now `0xffffffff`. `r11` was `0xc0` and is now `0x0`. `rip` was `0x555555555224` and is now `0x555555555229`. The instruction is 5 bytes long (`e8 17 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 623, line 158: `add rbx, [rbx+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x555555555229 <Show_Pieces.Show_Pieces_Next+39>:    add    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558030
0x555555558030:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555558070     93824992247920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x55555555522c     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558030
0x555555558030:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. That is the address: `0x555555558030`. That is the place that we call `Form+32`. `rbx` held `0x555555558030`. The memory at `[rbx+Piece.size]` holds 64 (in hex `0x40`). The processor calculates 0x555555558030 + 64 = 0x555555558070 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558030` and is now `0x555555558070`. `rip` was `0x555555555229` and is now `0x55555555522c`. The instruction is 3 bytes long (`48 03 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558030` (`Form+32`): `40 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 64 (in hex `0x40`).

#### Step 65 of 623, line 159: `lea rax, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x55555555522c <Show_Pieces.Show_Pieces_Next+42>:    lea    rax,[rip+0x2efd]        # 0x555555558130
(gdb) stepi
(gdb) info registers
* rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555233     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558130` goes into `rax`. This is the address of `Form+288`.
- **Registers:**  `rax` was `0x6` and is now `0x555555558130`. `rip` was `0x55555555522c` and is now `0x555555555233`. The instruction is 7 bytes long (`48 8d 05 fd 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 623, line 160: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555555233 <Show_Pieces.Show_Pieces_Next+49>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555236     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555558070`, with `rax`, which holds `0x555555558130`. Secretly it subtracts: 0x555555558070 − 0x555555558130 = -192. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555233` and is now `0x555555555236`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 623, line 161: `jb .Show_Pieces_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555236 <Show_Pieces.Show_Pieces_Next+52>:    jb     0x555555555202 <Show_Pieces.Show_Pieces_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555202     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Pieces_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555236` and is now `0x555555555202`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 623, line 149: `mov rsi, [rbx+Piece.size]`

*load the size*

```text
(gdb) x/i $rip
=> 0x555555555202 <Show_Pieces.Show_Pieces_Next>:    mov    rsi,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558070
0x555555558070:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
* rsi 0xc0               192                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555205     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558070
0x555555558070:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558070`. That is the address: `0x555555558070`. That is the place that we call `Form+96`. It copies 8 bytes from the memory at `[rbx+Piece.size]` into `rsi`. The number is 192 (in hex `0xc0`). Before, `rsi` held `0x7fffffffe591`. That old number is gone now. The memory at `[rbx+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffe591` and is now `0xc0`. `rip` was `0x555555555202` and is now `0x555555555205`. The instruction is 3 bytes long (`48 8b 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558070` (`Form+96`): `c0 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 192 (in hex `0xc0`).

#### Step 69 of 623, line 150: `mov eax, '-'`

*expect a free piece*

```text
(gdb) x/i $rip
=> 0x555555555205 <Show_Pieces.Show_Pieces_Next+3>:    mov    eax,0x2d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0xc0               192                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x55555555520a     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 45 (in hex `0x2d`) into `eax`. That fills 4 bytes. Before, `eax` held `0x55558130`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558130` and is now `0x2d`. `rip` was `0x555555555205` and is now `0x55555555520a`. The instruction is 5 bytes long (`b8 2d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 623, line 151: `mov r10d, '#'`

*and this for a used one*

```text
(gdb) x/i $rip
=> 0x55555555520a <Show_Pieces.Show_Pieces_Next+8>:    mov    r10d,0x23
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920       * r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0xc0               192                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555210     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 35 (in hex `0x23`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0xffffffff` (with a sign that is -1). That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0xffffffff` and is now `0x23`. `rip` was `0x55555555520a` and is now `0x555555555210`. The instruction is 6 bytes long (`41 ba 23 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 623, line 152: `cmp qword [rbx+Piece.free], 0`

*is it used?*

```text
(gdb) x/i $rip
=> 0x555555555210 <Show_Pieces.Show_Pieces_Next+14>:    cmp    QWORD PTR [rbx+0x8],0x0
(gdb) x/8xb 0x555555558078
0x555555558078:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0xc0               192                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555215     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558078
0x555555558078:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558070`. It calculates `rbx+0x8` and gets `0x555555558078`. That is the place that we call `Form+104`. `cmp` compares the memory at `[rbx+Piece.free]`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555210` and is now `0x555555555215`. The instruction is 5 bytes long (`48 83 7b 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558078` (`Form+104`): `01 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 72 of 623, line 153: `cmove eax, r10d`

*yes, take the other letter*

```text
(gdb) x/i $rip
=> 0x555555555215 <Show_Pieces.Show_Pieces_Next+19>:    cmove  eax,r10d
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0xc0               192                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555219     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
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

#### Step 73 of 623, line 154: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555219 <Show_Pieces.Show_Pieces_Next+23>:    lea    rdi,[rip+0x2df0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0xc0               192                    r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555220     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe560` and is now `0x555555558010`. `rip` was `0x555555555219` and is now `0x555555555220`. The instruction is 7 bytes long (`48 8d 3d f0 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 623, line 155: `mov edx, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555220 <Show_Pieces.Show_Pieces_Next+30>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x2d               45                     r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0xc0               192                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555222     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 45 (in hex `0x2d`). Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2d`. `rip` was `0x555555555220` and is now `0x555555555222`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 623, line 156: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555222 <Show_Pieces.Show_Pieces_Next+32>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x2d               45                     r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0xc0               192                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555224     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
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

#### Step 76 of 623, line 157: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555224 <Show_Pieces.Show_Pieces_Next+34>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920       * r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
* rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555229     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7`. `rdx` was `0x2d` and is now `0x0`. `rsi` was `0xc0` and is now `0x7fffffffe591`. `rdi` was `0x555555558010` and is now `0x7fffffffe560`. `r10` was `0x23` and is now `0xffffffff`. `rip` was `0x555555555224` and is now `0x555555555229`. The instruction is 5 bytes long (`e8 17 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 77 of 623, line 158: `add rbx, [rbx+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x555555555229 <Show_Pieces.Show_Pieces_Next+39>:    add    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558070
0x555555558070:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555558130     93824992248112         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x55555555522c     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558070
0x555555558070:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558070`. That is the address: `0x555555558070`. That is the place that we call `Form+96`. `rbx` held `0x555555558070`. The memory at `[rbx+Piece.size]` holds 192 (in hex `0xc0`). The processor calculates 0x555555558070 + 192 = 0x555555558130 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558070` and is now `0x555555558130`. `rip` was `0x555555555229` and is now `0x55555555522c`. The instruction is 3 bytes long (`48 03 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558070` (`Form+96`): `c0 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 192 (in hex `0xc0`).

#### Step 78 of 623, line 159: `lea rax, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x55555555522c <Show_Pieces.Show_Pieces_Next+42>:    lea    rax,[rip+0x2efd]        # 0x555555558130
(gdb) stepi
(gdb) info registers
* rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555233     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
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

#### Step 79 of 623, line 160: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555555233 <Show_Pieces.Show_Pieces_Next+49>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555236     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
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

#### Step 80 of 623, line 161: `jb .Show_Pieces_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555236 <Show_Pieces.Show_Pieces_Next+52>:    jb     0x555555555202 <Show_Pieces.Show_Pieces_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555238     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555236` and is now `0x555555555238`. The instruction is 2 bytes long (`72 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 623, line 162: `mov edi, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555238 <Show_Pieces.Show_Pieces_Next+54>:    mov    edi,0xa
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
* rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x55555555523d     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe560` (with a sign that is -6816). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe560` and is now `0xa`. `rip` was `0x555555555238` and is now `0x55555555523d`. The instruction is 5 bytes long (`bf 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 623, line 163: `call putchar wrt ..plt`

*end the line*

```text
(gdb) x/i $rip
=> 0x55555555523d <Show_Pieces.Show_Pieces_Next+59>:    call   0x555555555030 <putchar@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555555242
(gdb) continue
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0xffffffff         4294967295             ss     0x2b               43
* rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
* rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
* rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555242     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555526b
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555558130` and is now `0xa`. `rcx` was `0x0` and is now `0x7ffff7e14750`. `rdx` was `0x0` and is now `0x7ffff7e14750`. `rsi` was `0x7fffffffe591` and is now `0x555555559026`. `rdi` was `0xa` and is now `0x7ffff7e13580`. `rip` was `0x55555555523d` and is now `0x555555555242`. The instruction is 5 bytes long (`e8 ee fd ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 83 of 623, line 165: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555242 <Show_Pieces.Show_Pieces_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558040     93824992247872         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555243     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x000055555555526b    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x555555558040`. Then `rsp` becomes 8 larger: `0x7fffffffe740` becomes `0x7fffffffe748`.
- **Registers:**  `rbx` was `0x555555558130` and is now `0x555555558040`. `rsp` was `0x7fffffffe740` and is now `0x7fffffffe748`. `rip` was `0x555555555242` and is now `0x555555555243`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe740`. There stood `40 80 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 84 of 623, line 166: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555243 <Show_Pieces.Show_Pieces_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe750     0x7fffffffe750       * rip    0x55555555526b     <main+39>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe780:    0x00007fffffffe860    0x00007fffffffe8a8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555526b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe748` and is now `0x7fffffffe750`. `rip` was `0x555555555243` and is now `0x55555555526b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe748`. There stood `6b 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 85 of 623, line 189: `mov edi, 20`

*load the size*

```text
(gdb) x/i $rip
=> 0x55555555526b <main+39>:    mov    edi,0x14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
* rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe750     0x7fffffffe750       * rip    0x555555555270     <main+44>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe780:    0x00007fffffffe860    0x00007fffffffe8a8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 20 (in hex `0x14`) into `edi`. That fills 4 bytes. Before, `edi` held `0xf7e13580`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x14`. `rip` was `0x55555555526b` and is now `0x555555555270`. The instruction is 5 bytes long (`bf 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 623, line 190: `call Give`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x555555555270 <main+44>:    call   0x555555555167 <Give.Give_Start>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555167     <Give.Give_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555275`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Give`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe750` and is now `0x7fffffffe748`. `rip` was `0x555555555270` and is now `0x555555555167`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe748`, holds `75 52 55 55 55 55 00 00`. As a number that is `0x555555555275`.

#### Step 87 of 623, line 77: `lea r10d, [rdi+Piece_size+15]`

*add the header and a rest*

```text
(gdb) x/i $rip
=> 0x555555555167 <Give.Give_Start>:    lea    r10d,[rdi+0x1f]
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872       * r10 0x33               51                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x55555555516b     <Give.Give_Start+4>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rdi` holds 20 (in hex `0x14`). The result 51 (in hex `0x33`) goes into `r10d`.
- **Registers:**  `r10` was `0xffffffff` and is now `0x33`. `rip` was `0x555555555167` and is now `0x55555555516b`. The instruction is 4 bytes long (`44 8d 57 1f`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 623, line 78: `and r10d, ~15`

*round to a multiple of 16*

```text
(gdb) x/i $rip
=> 0x55555555516b <Give.Give_Start+4>:    and    r10d,0xfffffff0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872       * r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x55555555516f     <Give.Give_Start+8>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0011 0011 first1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0011 0000 result = 48`
- **Registers:**  `r10` was `0x33` and is now `0x30`. `rip` was `0x55555555516b` and is now `0x55555555516f`. The instruction is 4 bytes long (`41 83 e2 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 623, line 79: `lea rax, [Block]`

*begin with the first piece*

```text
(gdb) x/i $rip
=> 0x55555555516f <Give.Give_Start+8>:    lea    rax,[rip+0x2eba]        # 0x555555558030
(gdb) stepi
(gdb) info registers
* rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555176     <Give.Give_Start+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rax`. This is the address of `Form+32`.
- **Registers:**  `rax` was `0xa` and is now `0x555555558030`. `rip` was `0x55555555516f` and is now `0x555555555176`. The instruction is 7 bytes long (`48 8d 05 ba 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 623, line 80: `lea r11, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x555555555176 <Give.Give_Start+15>:    lea    r11,[rip+0x2fb3]        # 0x555555558130
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240      * r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x55555555517d     <Give.Give_Look>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558130` goes into `r11`. This is the address of `Form+288`.
- **Registers:**  `r11` was `0x0` and is now `0x555555558130`. `rip` was `0x555555555176` and is now `0x55555555517d`. The instruction is 7 bytes long (`4c 8d 1d b3 2f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 623, line 82: `cmp qword [rax+Piece.free], 0`

*does somebody use it?*

```text
(gdb) x/i $rip
=> 0x55555555517d <Give.Give_Look>:    cmp    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x555555558038
0x555555558038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555182     <Give.Give_Look+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558038
0x555555558038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558030`. It calculates `rax+0x8` and gets `0x555555558038`. That is the place that we call `Form+40`. `cmp` compares the memory at `[rax+Piece.free]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555182`. The instruction is 5 bytes long (`48 83 78 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558038` (`Form+40`): `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 92 of 623, line 83: `je .Give_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x555555555182 <Give.Give_Look+5>:    je     0x555555555189 <Give.Give_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558030     93824992247856         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555189     <Give.Give_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Give_Next`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555182` and is now `0x555555555189`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 623, line 87: `add rax, [rax+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x555555555189 <Give.Give_Next>:    add    rax,QWORD PTR [rax]
(gdb) x/8xb 0x555555558030
0x555555558030:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x55555555518c     <Give.Give_Next+3>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558030
0x555555558030:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558030`. That is the address: `0x555555558030`. That is the place that we call `Form+32`. `rax` held `0x555555558030`. The memory at `[rax+Piece.size]` holds 64 (in hex `0x40`). The processor calculates 0x555555558030 + 64 = 0x555555558070 and puts the result into `rax`.
- **Registers:**  `rax` was `0x555555558030` and is now `0x555555558070`. `rip` was `0x555555555189` and is now `0x55555555518c`. The instruction is 3 bytes long (`48 03 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558030` (`Form+32`): `40 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 64 (in hex `0x40`).

#### Step 94 of 623, line 88: `cmp rax, r11`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x55555555518c <Give.Give_Next+3>:    cmp    rax,r11
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x55555555518f     <Give.Give_Next+6>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `rax`, which holds `0x555555558070`, with `r11`, which holds `0x555555558130`. Secretly it subtracts: 0x555555558070 − 0x555555558130 = -192. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555518c` and is now `0x55555555518f`. The instruction is 3 bytes long (`4c 39 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 623, line 89: `jb .Give_Look`

*no, look at it*

```text
(gdb) x/i $rip
=> 0x55555555518f <Give.Give_Next+6>:    jb     0x55555555517d <Give.Give_Look>
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x55555555517d     <Give.Give_Look>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Give_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555518f` and is now `0x55555555517d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 623, line 82: `cmp qword [rax+Piece.free], 0`

*does somebody use it?*

```text
(gdb) x/i $rip
=> 0x55555555517d <Give.Give_Look>:    cmp    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x555555558078
0x555555558078:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555182     <Give.Give_Look+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558078
0x555555558078:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558070`. It calculates `rax+0x8` and gets `0x555555558078`. That is the place that we call `Form+104`. `cmp` compares the memory at `[rax+Piece.free]`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555182`. The instruction is 5 bytes long (`48 83 78 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558078` (`Form+104`): `01 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 97 of 623, line 83: `je .Give_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x555555555182 <Give.Give_Look+5>:    je     0x555555555189 <Give.Give_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555184     <Give.Give_Look+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555182` and is now `0x555555555184`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 623, line 84: `cmp [rax+Piece.size], r10`

*is it large enough?*

```text
(gdb) x/i $rip
=> 0x555555555184 <Give.Give_Look+7>:    cmp    QWORD PTR [rax],r10
(gdb) x/8xb 0x555555558070
0x555555558070:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555187     <Give.Give_Look+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558070
0x555555558070:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558070`. That is the address: `0x555555558070`. That is the place that we call `Form+96`. `cmp` compares the memory at `[rax+Piece.size]`, which holds 192 (in hex `0xc0`), with `r10`, which holds 48 (in hex `0x30`). Secretly it subtracts: 192 − 48 = 144. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555184` and is now `0x555555555187`. The instruction is 3 bytes long (`4c 39 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558070` (`Form+96`): `c0 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 192 (in hex `0xc0`).

#### Step 99 of 623, line 85: `jae .Give_Found`

*yes, take it*

```text
(gdb) x/i $rip
=> 0x555555555187 <Give.Give_Look+10>:    jae    0x555555555194 <Give.Give_Found>
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558130     93824992248112         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555194     <Give.Give_Found>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was above or equal, without a sign? That is so when CF is 0. Right now `CF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Give_Found`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555187` and is now `0x555555555194`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 623, line 93: `mov r11, [rax+Piece.size]`

*load its size*

```text
(gdb) x/i $rip
=> 0x555555555194 <Give.Give_Found>:    mov    r11,QWORD PTR [rax]
(gdb) x/8xb 0x555555558070
0x555555558070:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240      * r11 0xc0               192                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555197     <Give.Give_Found+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558070
0x555555558070:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558070`. That is the address: `0x555555558070`. That is the place that we call `Form+96`. It copies 8 bytes from the memory at `[rax+Piece.size]` into `r11`. The number is 192 (in hex `0xc0`). Before, `r11` held `0x555555558130`. That old number is gone now. The memory at `[rax+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `r11` was `0x555555558130` and is now `0xc0`. `rip` was `0x555555555194` and is now `0x555555555197`. The instruction is 3 bytes long (`4c 8b 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558070` (`Form+96`): `c0 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 192 (in hex `0xc0`).

#### Step 101 of 623, line 94: `sub r11, r10`

*how much is left over?*

```text
(gdb) x/i $rip
=> 0x555555555197 <Give.Give_Found+3>:    sub    r11,r10
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240      * r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x55555555519a     <Give.Give_Found+6>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `r11` held 192 (in hex `0xc0`). `r10` holds 48 (in hex `0x30`). The processor calculates 192 − 48 = 144 and puts the result into `r11`.
- **Registers:**  `r11` was `0xc0` and is now `0x90`. `rip` was `0x555555555197` and is now `0x55555555519a`. The instruction is 3 bytes long (`4d 29 d3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 623, line 95: `cmp r11, SMALLEST`

*is it worth a cut?*

```text
(gdb) x/i $rip
=> 0x55555555519a <Give.Give_Found+6>:    cmp    r11,0x20
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x55555555519e     <Give.Give_Found+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `r11`, which holds 144 (in hex `0x90`), with the number 32 (in hex `0x20`). Secretly it subtracts: 144 − 32 = 112. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555519a` and is now `0x55555555519e`. The instruction is 4 bytes long (`49 83 fb 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 623, line 96: `jb .Give_Take`

*no, take all of it*

```text
(gdb) x/i $rip
=> 0x55555555519e <Give.Give_Found+10>:    jb     0x5555555551b0 <Give.Give_Take>
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551a0     <Give.Give_Found+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555519e` and is now `0x5555555551a0`. The instruction is 2 bytes long (`72 10`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 623, line 97: `mov [rax+Piece.size], r10`

*the first part is the room*

```text
(gdb) x/i $rip
=> 0x5555555551a0 <Give.Give_Found+12>:    mov    QWORD PTR [rax],r10
(gdb) x/8xb 0x555555558070
0x555555558070:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551a3     <Give.Give_Found+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558070
0x555555558070:    0x30    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558070`. That is the address: `0x555555558070`. That is the place that we call `Form+96`. It copies 8 bytes from `r10` into the memory at `[rax+Piece.size]`. The number is 48 (in hex `0x30`). Before, the memory at `[rax+Piece.size]` held 192 (in hex `0xc0`). That old number is gone now. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a0` and is now `0x5555555551a3`. The instruction is 3 bytes long (`4c 89 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558070` (`Form+96`) were `c0 00 00 00 00 00 00 00` and are now `30 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 48 (in hex `0x30`).

#### Step 105 of 623, line 98: `mov [rax+r10+Piece.size], r11`

*the second part is a new piece*

```text
(gdb) x/i $rip
=> 0x5555555551a3 <Give.Give_Found+15>:    mov    QWORD PTR [rax+r10*1],r11
(gdb) x/8xb 0x5555555580a0
0x5555555580a0:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551a7     <Give.Give_Found+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x5555555580a0
0x5555555580a0:    0x90    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558070` and `r10` holds 48 (in hex `0x30`). It calculates `rax+r10` and gets `0x5555555580a0`. That is the place that we call `Form+144`. It copies 8 bytes from `r11` into the memory at `[rax+r10+Piece.size]`. The number is 144 (in hex `0x90`). Before, the memory at `[rax+r10+Piece.size]` held `0`. That old number is gone now. `r11` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a3` and is now `0x5555555551a7`. The instruction is 4 bytes long (`4e 89 1c 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555555580a0` (`Form+144`) were `00 00 00 00 00 00 00 00` and are now `90 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 144 (in hex `0x90`).

#### Step 106 of 623, line 99: `mov qword [rax+r10+Piece.free], 1`

*nobody uses it*

```text
(gdb) x/i $rip
=> 0x5555555551a7 <Give.Give_Found+19>:    mov    QWORD PTR [rax+r10*1+0x8],0x1
(gdb) x/8xb 0x5555555580a8
0x5555555580a8:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551b0     <Give.Give_Take>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x5555555580a8
0x5555555580a8:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558070` and `r10` holds 48 (in hex `0x30`). It calculates `rax+r10+0x8` and gets `0x5555555580a8`. That is the place that we call `Form+152`. It puts the number `1` into the memory at `[rax+r10+Piece.free]`. That fills 8 bytes. Before, the memory at `[rax+r10+Piece.free]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x5555555551a7` and is now `0x5555555551b0`. The instruction is 9 bytes long (`4a c7 44 10 08 01 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555555580a8` (`Form+152`) were `00 00 00 00 00 00 00 00` and are now `01 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 107 of 623, line 101: `mov qword [rax+Piece.free], 0`

*the piece is used now*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <Give.Give_Take>:    mov    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x555555558078
0x555555558078:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551b8     <Give.Give_Take+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558078
0x555555558078:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558070`. It calculates `rax+0x8` and gets `0x555555558078`. That is the place that we call `Form+104`. It puts the number `0` into the memory at `[rax+Piece.free]`. That fills 8 bytes. Before, the memory at `[rax+Piece.free]` held `1`. That old number is gone now.
- **Registers:**  `rip` was `0x5555555551b0` and is now `0x5555555551b8`. The instruction is 8 bytes long (`48 c7 40 08 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558078` (`Form+104`) were `01 00 00 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 108 of 623, line 102: `add rax, Piece_size`

*the room begins behind the header*

```text
(gdb) x/i $rip
=> 0x5555555551b8 <Give.Give_Take+8>:    add    rax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551bc     <Give.Give_Take+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x0000555555555275    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `rax` held `0x555555558070`. The processor calculates 0x555555558070 + 16 = 0x555555558080 and puts the result into `rax`.
- **Registers:**  `rax` was `0x555555558070` and is now `0x555555558080`. `rip` was `0x5555555551b8` and is now `0x5555555551bc`. The instruction is 4 bytes long (`48 83 c0 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 623, line 103: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551bc <Give.Give_Take+12>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe8a8     140737488349352        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe750     0x7fffffffe750       * rip    0x555555555275     <main+49>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe780:    0x00007fffffffe860    0x00007fffffffe8a8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555275`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe748` and is now `0x7fffffffe750`. `rip` was `0x5555555551bc` and is now `0x555555555275`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe748`. There stood `75 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 110 of 623, line 191: `mov r12, rax`

*keep room 1*

```text
(gdb) x/i $rip
=> 0x555555555275 <main+49>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240      * r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe750     0x7fffffffe750       * rip    0x555555555278     <main+52>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe780:    0x00007fffffffe860    0x00007fffffffe8a8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x555555558080`. Before, `r12` held `0x7fffffffe8a8`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7fffffffe8a8` and is now `0x555555558080`. `rip` was `0x555555555275` and is now `0x555555555278`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 623, line 192: `call Show_Pieces`

*show all pieces*

```text
(gdb) x/i $rip
=> 0x555555555278 <main+52>:    call   0x5555555551fa <Show_Pieces.Show_Pieces_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x5555555551fa     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x000055555555527d    0x0000000000000000
0x7fffffffe758:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe768:    0x00007fffffffe8a8    0x0000000000000000
0x7fffffffe778:    0x00007ffff7c2a601    0x00007fffffffe860
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555527d`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Pieces`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe750` and is now `0x7fffffffe748`. `rip` was `0x555555555278` and is now `0x5555555551fa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe748`, holds `7d 52 55 55 55 55 00 00`. As a number that is `0x55555555527d`.

#### Step 112 of 623, line 146: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551fa <Show_Pieces.Show_Pieces_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x5555555551fb     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe748` becomes `0x7fffffffe740`. Then the number `0x555555558040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe748` and is now `0x7fffffffe740`. `rip` was `0x5555555551fa` and is now `0x5555555551fb`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe740`, holds `40 80 55 55 55 55 00 00`. As a number that is `0x555555558040`.

#### Step 113 of 623, line 147: `lea rbx, [Block]`

*begin with the first piece*

```text
(gdb) x/i $rip
=> 0x5555555551fb <Show_Pieces.Show_Pieces_Push_Registers+1>:    lea    rbx,[rip+0x2e2e]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
* rbx 0x555555558030     93824992247856         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555202     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rbx`. This is the address of `Form+32`.
- **Registers:**  `rbx` was `0x555555558040` and is now `0x555555558030`. `rip` was `0x5555555551fb` and is now `0x555555555202`. The instruction is 7 bytes long (`48 8d 1d 2e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 623, line 149: `mov rsi, [rbx+Piece.size]`

*load the size*

```text
(gdb) x/i $rip
=> 0x555555555202 <Show_Pieces.Show_Pieces_Next>:    mov    rsi,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558030
0x555555558030:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555558080     93824992247936         es     0x0                0
* rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555205     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558030
0x555555558030:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. That is the address: `0x555555558030`. That is the place that we call `Form+32`. It copies 8 bytes from the memory at `[rbx+Piece.size]` into `rsi`. The number is 64 (in hex `0x40`). Before, `rsi` held `0x555555559026`. That old number is gone now. The memory at `[rbx+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x555555559026` and is now `0x40`. `rip` was `0x555555555202` and is now `0x555555555205`. The instruction is 3 bytes long (`48 8b 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558030` (`Form+32`): `40 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 64 (in hex `0x40`).

#### Step 115 of 623, line 150: `mov eax, '-'`

*expect a free piece*

```text
(gdb) x/i $rip
=> 0x555555555205 <Show_Pieces.Show_Pieces_Next+3>:    mov    eax,0x2d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x30               48                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x55555555520a     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 45 (in hex `0x2d`) into `eax`. That fills 4 bytes. Before, `eax` held `0x55558080`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558080` and is now `0x2d`. `rip` was `0x555555555205` and is now `0x55555555520a`. The instruction is 5 bytes long (`b8 2d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 623, line 151: `mov r10d, '#'`

*and this for a used one*

```text
(gdb) x/i $rip
=> 0x55555555520a <Show_Pieces.Show_Pieces_Next+8>:    mov    r10d,0x23
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856       * r10 0x23               35                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555210     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 35 (in hex `0x23`) into `r10d`. That fills 4 bytes. Before, `r10d` held 48 (in hex `0x30`). That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x30` and is now `0x23`. `rip` was `0x55555555520a` and is now `0x555555555210`. The instruction is 6 bytes long (`41 ba 23 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 623, line 152: `cmp qword [rbx+Piece.free], 0`

*is it used?*

```text
(gdb) x/i $rip
=> 0x555555555210 <Show_Pieces.Show_Pieces_Next+14>:    cmp    QWORD PTR [rbx+0x8],0x0
(gdb) x/8xb 0x555555558038
0x555555558038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555215     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558038
0x555555558038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. It calculates `rbx+0x8` and gets `0x555555558038`. That is the place that we call `Form+40`. `cmp` compares the memory at `[rbx+Piece.free]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555210` and is now `0x555555555215`. The instruction is 5 bytes long (`48 83 7b 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558038` (`Form+40`): `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 118 of 623, line 153: `cmove eax, r10d`

*yes, take the other letter*

```text
(gdb) x/i $rip
=> 0x555555555215 <Show_Pieces.Show_Pieces_Next+19>:    cmove  eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x23               35                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555219     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is yes, so it copies 35 (in hex `0x23`) from `r10d` into `eax`.
- **Registers:**  `rax` was `0x2d` and is now `0x23`. `rip` was `0x555555555215` and is now `0x555555555219`. The instruction is 4 bytes long (`41 0f 44 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 623, line 154: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555219 <Show_Pieces.Show_Pieces_Next+23>:    lea    rdi,[rip+0x2df0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555220     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x14` and is now `0x555555558010`. `rip` was `0x555555555219` and is now `0x555555555220`. The instruction is 7 bytes long (`48 8d 3d f0 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 623, line 155: `mov edx, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555220 <Show_Pieces.Show_Pieces_Next+30>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
* rdx 0x23               35                     r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555222     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 35 (in hex `0x23`). Before, `edx` held `0xf7e14750`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7ffff7e14750` and is now `0x23`. `rip` was `0x555555555220` and is now `0x555555555222`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 623, line 156: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555222 <Show_Pieces.Show_Pieces_Next+32>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x23               35                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x90               144                    ds     0x0                0
  rdx 0x23               35                     r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x40               64                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555224     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 35 (in hex `0x23`).
- **Registers:**  `rax` was `0x23` and is now `0x0`. `rip` was `0x555555555222` and is now `0x555555555224`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 623, line 157: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555224 <Show_Pieces.Show_Pieces_Next+34>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856       * r10 0xffffffff         4294967295             ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
* rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555229     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x6`. `rcx` was `0x7ffff7e14750` and is now `0x0`. `rdx` was `0x23` and is now `0x0`. `rsi` was `0x40` and is now `0x7fffffffe591`. `rdi` was `0x555555558010` and is now `0x7fffffffe560`. `r10` was `0x23` and is now `0xffffffff`. `r11` was `0x90` and is now `0x0`. `rip` was `0x555555555224` and is now `0x555555555229`. The instruction is 5 bytes long (`e8 17 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 123 of 623, line 158: `add rbx, [rbx+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x555555555229 <Show_Pieces.Show_Pieces_Next+39>:    add    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558030
0x555555558030:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555558070     93824992247920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x55555555522c     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558030
0x555555558030:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. That is the address: `0x555555558030`. That is the place that we call `Form+32`. `rbx` held `0x555555558030`. The memory at `[rbx+Piece.size]` holds 64 (in hex `0x40`). The processor calculates 0x555555558030 + 64 = 0x555555558070 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558030` and is now `0x555555558070`. `rip` was `0x555555555229` and is now `0x55555555522c`. The instruction is 3 bytes long (`48 03 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558030` (`Form+32`): `40 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 64 (in hex `0x40`).

#### Step 124 of 623, line 159: `lea rax, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x55555555522c <Show_Pieces.Show_Pieces_Next+42>:    lea    rax,[rip+0x2efd]        # 0x555555558130
(gdb) stepi
(gdb) info registers
* rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555233     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558130` goes into `rax`. This is the address of `Form+288`.
- **Registers:**  `rax` was `0x6` and is now `0x555555558130`. `rip` was `0x55555555522c` and is now `0x555555555233`. The instruction is 7 bytes long (`48 8d 05 fd 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 623, line 160: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555555233 <Show_Pieces.Show_Pieces_Next+49>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555236     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555558070`, with `rax`, which holds `0x555555558130`. Secretly it subtracts: 0x555555558070 − 0x555555558130 = -192. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555233` and is now `0x555555555236`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 623, line 161: `jb .Show_Pieces_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555236 <Show_Pieces.Show_Pieces_Next+52>:    jb     0x555555555202 <Show_Pieces.Show_Pieces_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555202     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Pieces_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555236` and is now `0x555555555202`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 623, line 149: `mov rsi, [rbx+Piece.size]`

*load the size*

```text
(gdb) x/i $rip
=> 0x555555555202 <Show_Pieces.Show_Pieces_Next>:    mov    rsi,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558070
0x555555558070:    0x30    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
* rsi 0x30               48                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555205     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558070
0x555555558070:    0x30    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558070`. That is the address: `0x555555558070`. That is the place that we call `Form+96`. It copies 8 bytes from the memory at `[rbx+Piece.size]` into `rsi`. The number is 48 (in hex `0x30`). Before, `rsi` held `0x7fffffffe591`. That old number is gone now. The memory at `[rbx+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffe591` and is now `0x30`. `rip` was `0x555555555202` and is now `0x555555555205`. The instruction is 3 bytes long (`48 8b 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558070` (`Form+96`): `30 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 48 (in hex `0x30`).

#### Step 128 of 623, line 150: `mov eax, '-'`

*expect a free piece*

```text
(gdb) x/i $rip
=> 0x555555555205 <Show_Pieces.Show_Pieces_Next+3>:    mov    eax,0x2d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x30               48                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x55555555520a     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 45 (in hex `0x2d`) into `eax`. That fills 4 bytes. Before, `eax` held `0x55558130`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558130` and is now `0x2d`. `rip` was `0x555555555205` and is now `0x55555555520a`. The instruction is 5 bytes long (`b8 2d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 623, line 151: `mov r10d, '#'`

*and this for a used one*

```text
(gdb) x/i $rip
=> 0x55555555520a <Show_Pieces.Show_Pieces_Next+8>:    mov    r10d,0x23
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920       * r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x30               48                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555210     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 35 (in hex `0x23`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0xffffffff` (with a sign that is -1). That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0xffffffff` and is now `0x23`. `rip` was `0x55555555520a` and is now `0x555555555210`. The instruction is 6 bytes long (`41 ba 23 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 623, line 152: `cmp qword [rbx+Piece.free], 0`

*is it used?*

```text
(gdb) x/i $rip
=> 0x555555555210 <Show_Pieces.Show_Pieces_Next+14>:    cmp    QWORD PTR [rbx+0x8],0x0
(gdb) x/8xb 0x555555558078
0x555555558078:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x30               48                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555215     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558078
0x555555558078:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558070`. It calculates `rbx+0x8` and gets `0x555555558078`. That is the place that we call `Form+104`. `cmp` compares the memory at `[rbx+Piece.free]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555210` and is now `0x555555555215`. The instruction is 5 bytes long (`48 83 7b 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558078` (`Form+104`): `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 131 of 623, line 153: `cmove eax, r10d`

*yes, take the other letter*

```text
(gdb) x/i $rip
=> 0x555555555215 <Show_Pieces.Show_Pieces_Next+19>:    cmove  eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x23               35                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x30               48                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555219     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is yes, so it copies 35 (in hex `0x23`) from `r10d` into `eax`.
- **Registers:**  `rax` was `0x2d` and is now `0x23`. `rip` was `0x555555555215` and is now `0x555555555219`. The instruction is 4 bytes long (`41 0f 44 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 623, line 154: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555219 <Show_Pieces.Show_Pieces_Next+23>:    lea    rdi,[rip+0x2df0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x30               48                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555220     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe560` and is now `0x555555558010`. `rip` was `0x555555555219` and is now `0x555555555220`. The instruction is 7 bytes long (`48 8d 3d f0 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 623, line 155: `mov edx, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555220 <Show_Pieces.Show_Pieces_Next+30>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x23               35                     r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x30               48                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555222     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 35 (in hex `0x23`). Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x23`. `rip` was `0x555555555220` and is now `0x555555555222`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 623, line 156: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555222 <Show_Pieces.Show_Pieces_Next+32>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x23               35                     r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x30               48                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555224     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 35 (in hex `0x23`).
- **Registers:**  `rax` was `0x23` and is now `0x0`. `rip` was `0x555555555222` and is now `0x555555555224`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 623, line 157: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555224 <Show_Pieces.Show_Pieces_Next+34>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558070     93824992247920       * r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
* rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555229     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x6`. `rdx` was `0x23` and is now `0x0`. `rsi` was `0x30` and is now `0x7fffffffe591`. `rdi` was `0x555555558010` and is now `0x7fffffffe560`. `r10` was `0x23` and is now `0xffffffff`. `rip` was `0x555555555224` and is now `0x555555555229`. The instruction is 5 bytes long (`e8 17 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 136 of 623, line 158: `add rbx, [rbx+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x555555555229 <Show_Pieces.Show_Pieces_Next+39>:    add    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558070
0x555555558070:    0x30    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
* rbx 0x5555555580a0     93824992247968         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x55555555522c     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558070
0x555555558070:    0x30    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558070`. That is the address: `0x555555558070`. That is the place that we call `Form+96`. `rbx` held `0x555555558070`. The memory at `[rbx+Piece.size]` holds 48 (in hex `0x30`). The processor calculates 0x555555558070 + 48 = 0x5555555580a0 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558070` and is now `0x5555555580a0`. `rip` was `0x555555555229` and is now `0x55555555522c`. The instruction is 3 bytes long (`48 03 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558070` (`Form+96`): `30 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 48 (in hex `0x30`).

#### Step 137 of 623, line 159: `lea rax, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x55555555522c <Show_Pieces.Show_Pieces_Next+42>:    lea    rax,[rip+0x2efd]        # 0x555555558130
(gdb) stepi
(gdb) info registers
* rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580a0     93824992247968         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555233     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558130` goes into `rax`. This is the address of `Form+288`.
- **Registers:**  `rax` was `0x6` and is now `0x555555558130`. `rip` was `0x55555555522c` and is now `0x555555555233`. The instruction is 7 bytes long (`48 8d 05 fd 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 623, line 160: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555555233 <Show_Pieces.Show_Pieces_Next+49>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580a0     93824992247968         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555236     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x5555555580a0`, with `rax`, which holds `0x555555558130`. Secretly it subtracts: 0x5555555580a0 − 0x555555558130 = -144. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555233` and is now `0x555555555236`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 623, line 161: `jb .Show_Pieces_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555236 <Show_Pieces.Show_Pieces_Next+52>:    jb     0x555555555202 <Show_Pieces.Show_Pieces_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580a0     93824992247968         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555202     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Pieces_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555236` and is now `0x555555555202`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 140 of 623, line 149: `mov rsi, [rbx+Piece.size]`

*load the size*

```text
(gdb) x/i $rip
=> 0x555555555202 <Show_Pieces.Show_Pieces_Next>:    mov    rsi,QWORD PTR [rbx]
(gdb) x/8xb 0x5555555580a0
0x5555555580a0:    0x90    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580a0     93824992247968         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
* rsi 0x90               144                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555205     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x5555555580a0
0x5555555580a0:    0x90    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555580a0`. That is the address: `0x5555555580a0`. That is the place that we call `Form+144`. It copies 8 bytes from the memory at `[rbx+Piece.size]` into `rsi`. The number is 144 (in hex `0x90`). Before, `rsi` held `0x7fffffffe591`. That old number is gone now. The memory at `[rbx+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffe591` and is now `0x90`. `rip` was `0x555555555202` and is now `0x555555555205`. The instruction is 3 bytes long (`48 8b 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555580a0` (`Form+144`): `90 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 144 (in hex `0x90`).

#### Step 141 of 623, line 150: `mov eax, '-'`

*expect a free piece*

```text
(gdb) x/i $rip
=> 0x555555555205 <Show_Pieces.Show_Pieces_Next+3>:    mov    eax,0x2d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580a0     93824992247968         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x90               144                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x55555555520a     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 45 (in hex `0x2d`) into `eax`. That fills 4 bytes. Before, `eax` held `0x55558130`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558130` and is now `0x2d`. `rip` was `0x555555555205` and is now `0x55555555520a`. The instruction is 5 bytes long (`b8 2d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 623, line 151: `mov r10d, '#'`

*and this for a used one*

```text
(gdb) x/i $rip
=> 0x55555555520a <Show_Pieces.Show_Pieces_Next+8>:    mov    r10d,0x23
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580a0     93824992247968       * r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x90               144                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555210     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 35 (in hex `0x23`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0xffffffff` (with a sign that is -1). That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0xffffffff` and is now `0x23`. `rip` was `0x55555555520a` and is now `0x555555555210`. The instruction is 6 bytes long (`41 ba 23 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 623, line 152: `cmp qword [rbx+Piece.free], 0`

*is it used?*

```text
(gdb) x/i $rip
=> 0x555555555210 <Show_Pieces.Show_Pieces_Next+14>:    cmp    QWORD PTR [rbx+0x8],0x0
(gdb) x/8xb 0x5555555580a8
0x5555555580a8:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580a0     93824992247968         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x90               144                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555215     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x5555555580a8
0x5555555580a8:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555580a0`. It calculates `rbx+0x8` and gets `0x5555555580a8`. That is the place that we call `Form+152`. `cmp` compares the memory at `[rbx+Piece.free]`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555210` and is now `0x555555555215`. The instruction is 5 bytes long (`48 83 7b 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555580a8` (`Form+152`): `01 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 144 of 623, line 153: `cmove eax, r10d`

*yes, take the other letter*

```text
(gdb) x/i $rip
=> 0x555555555215 <Show_Pieces.Show_Pieces_Next+19>:    cmove  eax,r10d
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580a0     93824992247968         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x90               144                    r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555219     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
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

#### Step 145 of 623, line 154: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555219 <Show_Pieces.Show_Pieces_Next+23>:    lea    rdi,[rip+0x2df0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580a0     93824992247968         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x90               144                    r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555220     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe560` and is now `0x555555558010`. `rip` was `0x555555555219` and is now `0x555555555220`. The instruction is 7 bytes long (`48 8d 3d f0 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 623, line 155: `mov edx, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555220 <Show_Pieces.Show_Pieces_Next+30>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580a0     93824992247968         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x2d               45                     r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x90               144                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555222     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 45 (in hex `0x2d`). Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2d`. `rip` was `0x555555555220` and is now `0x555555555222`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 623, line 156: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555222 <Show_Pieces.Show_Pieces_Next+32>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580a0     93824992247968         r10 0x23               35                     ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x2d               45                     r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x90               144                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555224     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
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

#### Step 148 of 623, line 157: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555224 <Show_Pieces.Show_Pieces_Next+34>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555555580a0     93824992247968       * r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
* rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555229     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7`. `rdx` was `0x2d` and is now `0x0`. `rsi` was `0x90` and is now `0x7fffffffe591`. `rdi` was `0x555555558010` and is now `0x7fffffffe560`. `r10` was `0x23` and is now `0xffffffff`. `rip` was `0x555555555224` and is now `0x555555555229`. The instruction is 5 bytes long (`e8 17 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 149 of 623, line 158: `add rbx, [rbx+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x555555555229 <Show_Pieces.Show_Pieces_Next+39>:    add    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x5555555580a0
0x5555555580a0:    0x90    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555558130     93824992248112         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x55555555522c     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
0x7fffffffe750:    0x0000000000000000    0x00007ffff7ffd000
0x7fffffffe760:    0x0000000000000001    0x00007fffffffe8a8
0x7fffffffe770:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x5555555580a0
0x5555555580a0:    0x90    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555580a0`. That is the address: `0x5555555580a0`. That is the place that we call `Form+144`. `rbx` held `0x5555555580a0`. The memory at `[rbx+Piece.size]` holds 144 (in hex `0x90`). The processor calculates 0x5555555580a0 + 144 = 0x555555558130 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555555580a0` and is now `0x555555558130`. `rip` was `0x555555555229` and is now `0x55555555522c`. The instruction is 3 bytes long (`48 03 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555580a0` (`Form+144`): `90 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 144 (in hex `0x90`).

#### Step 150 of 623, line 159: `lea rax, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x55555555522c <Show_Pieces.Show_Pieces_Next+42>:    lea    rax,[rip+0x2efd]        # 0x555555558130
(gdb) stepi
(gdb) info registers
* rax 0x555555558130     93824992248112         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558130     93824992248112         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558080     93824992247936         es     0x0                0
  rsi 0x7fffffffe591     140737488348561        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe560     140737488348512        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe820     0x7fffffffe820         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555233     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000555555558040    0x000055555555527d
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

---

## `holes.asm`: the source code

```nasm
;
; FILE: holes.asm
;
; DESCRIPTION:
; Enough free memory, but no room.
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
Text:
  db        "address of the last room: %d", 10, 0               ; last line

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
; @brief   Makes two holes and asks for a large room.
;
; @details Both holes together would be large enough.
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
  push      r15                                                 ; push r15 to the stack
  call      Start_Heap                                          ; begin with one free piece
  call      Show_Pieces                                         ; show it
  mov       edi, 48                                             ; load the size
  call      Give                                                ; ask for a room
  mov       rbx, rax                                            ; keep room 0
  call      Show_Pieces                                         ; show all pieces
  mov       edi, 48                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r12, rax                                            ; keep room 1
  call      Show_Pieces                                         ; show all pieces
  mov       edi, 48                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r13, rax                                            ; keep room 2
  call      Show_Pieces                                         ; show all pieces
  mov       edi, 48                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r14, rax                                            ; keep room 3
  call      Show_Pieces                                         ; show all pieces
  mov       rdi, rbx                                            ; load address of room 0
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
  mov       rdi, r13                                            ; load address of room 2
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
  mov       edi, 100                                            ; load the size
  call      Give                                                ; ask for a room
  mov       r15, rax                                            ; keep room 4
  call      Show_Pieces                                         ; show all pieces
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, r15d                                           ; load the address
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       r15                                                 ; pop r15 from the stack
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
| 36       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 37       | `db "address of the last room: %d", 10, 0`                | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 43       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 44       | `alignb 16`                                               | It leaves bytes empty until the address is divisible by 16.  |
| 45       | `Block:`                                                  | A name for the memory that follows. In the code, `Block` is the address of its first byte, and `[Block]` is what lies there. |
| 46       | `resb SIZE`                                               | It reserves room in memory: `SIZE` times 1 byte. It is 0 when the program starts. |
| 52       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 62       | `Start_Heap:`                                             | The function `Start_Heap` begins here. What it does: Makes one free piece out of the whole block. |
| 63       | `.Start_Heap_Write:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Heap_Write`. |
| 64       | `lea rax, [Block]`                                        | It works out the address of `Block` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `mov qword [rax+Piece.size], SIZE`                        | It copies the number `SIZE` (that is 256) into the memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes). The old number there is gone. No flag changes. |
| 66       | `mov qword [rax+Piece.free], 1`                           | It copies the number 1 into the memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 67       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 77       | `Give:`                                                   | The function `Give` begins here. What it does: Searches the first free piece that is large enough. |
| 78       | `.Give_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Start`. |
| 79       | `lea r10d, [rdi+Piece_size+15]`                           | It works out the address in `rdi` plus the address of `Piece_size` plus 15 and puts this address into `r10d`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `and r10d, ~15`                                           | It keeps the bits of `r10d` where the number `~15` also has a 1, and sets all others to 0. Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 81       | `lea rax, [Block]`                                        | It works out the address of `Block` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `lea r11, [Block+SIZE]`                                   | It works out the address of `Block` plus `SIZE` (that is 256) and puts this address into `r11`. It only calculates: it does not read the memory. No flag changes. |
| 83       | `.Give_Look:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Look`. |
| 84       | `cmp qword [rax+Piece.free], 0`                           | It compares the number in memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 85       | `je .Give_Next`                                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Give_Next`. If no, it simply goes on with the next line. |
| 86       | `cmp [rax+Piece.size], r10`                               | It compares the number in memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes) with the number in `r10`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 87       | `jae .Give_Found`                                         | It asks: was the first number above or equal, without a sign? The flags know it: yes means CF is 0. If yes, the program goes on at `.Give_Found`. If no, it simply goes on with the next line. |
| 88       | `.Give_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Next`. |
| 89       | `add rax, [rax+Piece.size]`                               | It adds the number in memory at the address in `rax` plus the distance of the field `Piece.size` to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 90       | `cmp rax, r11`                                            | It compares the number in `rax` (8 bytes) with the number in `r11`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 91       | `jb .Give_Look`                                           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Give_Look`. If no, it simply goes on with the next line. |
| 92       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 93       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 94       | `.Give_Found:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Found`. |
| 95       | `mov r11, [rax+Piece.size]`                               | It goes to the memory at the address in `rax` plus the distance of the field `Piece.size`, reads 8 bytes and copies them into `r11`. The memory keeps its number. The old number in `r11` is gone. No flag changes. |
| 96       | `sub r11, r10`                                            | It subtracts the number in `r10` from `r11` (8 bytes). The difference stays in `r11`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 97       | `cmp r11, SMALLEST`                                       | It compares the number in `r11` (8 bytes) with the number `SMALLEST` (that is 32). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 98       | `jb .Give_Take`                                           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Give_Take`. If no, it simply goes on with the next line. |
| 99       | `mov [rax+Piece.size], r10`                               | It copies the number in `r10` into the memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes). The old number there is gone. No flag changes. |
| 100      | `mov [rax+r10+Piece.size], r11`                           | It copies the number in `r11` into the memory at the address in `rax` plus `r10` plus the distance of the field `Piece.size` (8 bytes). The old number there is gone. No flag changes. |
| 101      | `mov qword [rax+r10+Piece.free], 1`                       | It copies the number 1 into the memory at the address in `rax` plus `r10` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 102      | `.Give_Take:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Take`. |
| 103      | `mov qword [rax+Piece.free], 0`                           | It copies the number 0 into the memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 104      | `add rax, Piece_size`                                     | It adds the number `Piece_size` (the bytes of one whole `Piece`) to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 105      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 115      | `Take_Back:`                                              | The function `Take_Back` begins here. What it does: Makes a piece free and glues free neighbors together. |
| 116      | `.Take_Back_Free:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Free`. |
| 117      | `mov qword [rdi-Piece_size+Piece.free], 1`                | It copies the number 1 into the memory at the address in `rdi` minus the address of `Piece_size` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 118      | `lea rax, [Block]`                                        | It works out the address of `Block` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 119      | `lea r11, [Block+SIZE]`                                   | It works out the address of `Block` plus `SIZE` (that is 256) and puts this address into `r11`. It only calculates: it does not read the memory. No flag changes. |
| 120      | `.Take_Back_Look:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Look`. |
| 121      | `mov r10, rax`                                            | It copies the number in `rax` into `r10`. `rax` keeps its number, the old number in `r10` is gone. No flag changes. |
| 122      | `add r10, [rax+Piece.size]`                               | It adds the number in memory at the address in `rax` plus the distance of the field `Piece.size` to `r10` (8 bytes). The sum stays in `r10`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 123      | `cmp r10, r11`                                            | It compares the number in `r10` (8 bytes) with the number in `r11`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 124      | `jae .Take_Back_Done`                                     | It asks: was the first number above or equal, without a sign? The flags know it: yes means CF is 0. If yes, the program goes on at `.Take_Back_Done`. If no, it simply goes on with the next line. |
| 125      | `cmp qword [rax+Piece.free], 0`                           | It compares the number in memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 126      | `je .Take_Back_Next`                                      | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Take_Back_Next`. If no, it simply goes on with the next line. |
| 127      | `cmp qword [r10+Piece.free], 0`                           | It compares the number in memory at the address in `r10` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 128      | `je .Take_Back_Next`                                      | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Take_Back_Next`. If no, it simply goes on with the next line. |
| 129      | `mov r10, [r10+Piece.size]`                               | It goes to the memory at the address in `r10` plus the distance of the field `Piece.size`, reads 8 bytes and copies them into `r10`. The memory keeps its number. The old number in `r10` is gone. No flag changes. |
| 130      | `add [rax+Piece.size], r10`                               | It adds the number in `r10` to the memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 131      | `jmp .Take_Back_Look`                                     | It jumps to `.Take_Back_Look`, always, without a question. The program goes on there. No flag changes. |
| 132      | `.Take_Back_Next:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Next`. |
| 133      | `mov rax, r10`                                            | It copies the number in `r10` into `rax`. `r10` keeps its number, the old number in `rax` is gone. No flag changes. |
| 134      | `jmp .Take_Back_Look`                                     | It jumps to `.Take_Back_Look`, always, without a question. The program goes on there. No flag changes. |
| 135      | `.Take_Back_Done:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Done`. |
| 136      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 146      | `Show_Pieces:`                                            | The function `Show_Pieces` begins here. What it does: Shows the size of all pieces and who is free. |
| 147      | `.Show_Pieces_Push_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pieces_Push_Registers`. |
| 148      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 149      | `lea rbx, [Block]`                                        | It works out the address of `Block` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 150      | `.Show_Pieces_Next:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pieces_Next`. |
| 151      | `mov rsi, [rbx+Piece.size]`                               | It goes to the memory at the address in `rbx` plus the distance of the field `Piece.size`, reads 8 bytes and copies them into `rsi`. The memory keeps its number. The old number in `rsi` is gone. No flag changes. |
| 152      | `mov eax, '-'`                                            | It puts the letter - (code 45) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 153      | `mov r10d, '#'`                                           | It puts the letter \# (code 35) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 154      | `cmp qword [rbx+Piece.free], 0`                           | It compares the number in memory at the address in `rbx` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 155      | `cmove eax, r10d`                                         | It copies the number in `r10d` into `eax`, but only if both numbers were equal (ZF is 1). If not, `eax` keeps its number. There is no jump. No flag changes. |
| 156      | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 157      | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 158      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 159      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 160      | `add rbx, [rbx+Piece.size]`                               | It adds the number in memory at the address in `rbx` plus the distance of the field `Piece.size` to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 161      | `lea rax, [Block+SIZE]`                                   | It works out the address of `Block` plus `SIZE` (that is 256) and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 162      | `cmp rbx, rax`                                            | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 163      | `jb .Show_Pieces_Next`                                    | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Show_Pieces_Next`. If no, it simply goes on with the next line. |
| 164      | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 165      | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 166      | `.Show_Pieces_Pop_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pieces_Pop_Registers`. |
| 167      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 168      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 178      | `main:`                                                   | The function `main` begins here. What it does: Makes two holes and asks for a large room. |
| 179      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 180      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 181      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 182      | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 183      | `push r14`                                                | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 184      | `push r15`                                                | It puts the number in `r15` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 185      | `call Start_Heap`                                         | It calls the function `Start_Heap`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Heap`. When `Start_Heap` is done, its `ret` comes back to the next line. What `Start_Heap` does: Makes one free piece out of the whole block. |
| 186      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 187      | `mov edi, 48`                                             | It puts the number 48 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 188      | `call Give`                                               | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 189      | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 190      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 191      | `mov edi, 48`                                             | It puts the number 48 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 192      | `call Give`                                               | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 193      | `mov r12, rax`                                            | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 194      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 195      | `mov edi, 48`                                             | It puts the number 48 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 196      | `call Give`                                               | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 197      | `mov r13, rax`                                            | It copies the number in `rax` into `r13`. `rax` keeps its number, the old number in `r13` is gone. No flag changes. |
| 198      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 199      | `mov edi, 48`                                             | It puts the number 48 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 200      | `call Give`                                               | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 201      | `mov r14, rax`                                            | It copies the number in `rax` into `r14`. `rax` keeps its number, the old number in `r14` is gone. No flag changes. |
| 202      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 203      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 204      | `call Take_Back`                                          | It calls the function `Take_Back`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Back`. When `Take_Back` is done, its `ret` comes back to the next line. What `Take_Back` does: Makes a piece free and glues free neighbors together. |
| 205      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 206      | `mov rdi, r13`                                            | It copies the number in `r13` into `rdi`. `r13` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 207      | `call Take_Back`                                          | It calls the function `Take_Back`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Back`. When `Take_Back` is done, its `ret` comes back to the next line. What `Take_Back` does: Makes a piece free and glues free neighbors together. |
| 208      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 209      | `mov edi, 100`                                            | It puts the number 100 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 210      | `call Give`                                               | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 211      | `mov r15, rax`                                            | It copies the number in `rax` into `r15`. `rax` keeps its number, the old number in `r15` is gone. No flag changes. |
| 212      | `call Show_Pieces`                                        | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 213      | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 214      | `mov esi, r15d`                                           | It copies the number in `r15d` into `esi`. `r15d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 215      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 216      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 217      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 218      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 219      | `pop r15`                                                 | It takes the top number from the stack and puts it into `r15`, then `rsp` becomes 8 larger. No flag changes. |
| 220      | `pop r14`                                                 | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 221      | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 222      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 223      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 224      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 230      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `holes` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK053
$ nasm -f elf64 holes.asm
$ gcc holes.o -o holes
$ gdb -q ./holes
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555244 in main ()
(gdb) x/i $rip
=> 0x555555555244 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 53 holes
```

#### Step 1 of 637, line 180: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555244 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe888     140737488349320        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe750     0x7fffffffe750       * rip    0x555555555245     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe760:    0x00007fffffffe840    0x00007fffffffe888
0x7fffffffe770:    0x00000001f7fc0000    0x0000555555555244
0x7fffffffe780:    0x00007fffffffe7c0    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe758` becomes `0x7fffffffe750`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe758` and is now `0x7fffffffe750`. `rip` was `0x555555555244` and is now `0x555555555245`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe750`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 637, line 181: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555245 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe888     140737488349320        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe748     0x7fffffffe748       * rip    0x555555555247     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
0x7fffffffe768:    0x00007fffffffe888    0x00000001f7fc0000
0x7fffffffe778:    0x0000555555555244    0x00007fffffffe7c0
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe750` becomes `0x7fffffffe748`. Then the number `0x7fffffffe888` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe750` and is now `0x7fffffffe748`. `rip` was `0x555555555245` and is now `0x555555555247`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe748`, holds `88 e8 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe888`.

#### Step 3 of 637, line 182: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555247 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe888     140737488349320        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe740     0x7fffffffe740       * rip    0x555555555249     <main+5>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe760:    0x00007fffffffe840    0x00007fffffffe888
0x7fffffffe770:    0x00000001f7fc0000    0x0000555555555244
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe748` becomes `0x7fffffffe740`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe748` and is now `0x7fffffffe740`. `rip` was `0x555555555247` and is now `0x555555555249`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe740`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 637, line 183: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555249 <main+5>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe888     140737488349320        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe738     0x7fffffffe738       * rip    0x55555555524b     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
0x7fffffffe768:    0x00007fffffffe888    0x00000001f7fc0000
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe740` becomes `0x7fffffffe738`. Then the number `0x7ffff7ffd000` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe740` and is now `0x7fffffffe738`. `rip` was `0x555555555249` and is now `0x55555555524b`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe738`, holds `00 d0 ff f7 ff 7f 00 00`. As a number that is `0x7ffff7ffd000`.

#### Step 5 of 637, line 184: `push r15`

*push r15 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555524b <main+7>:    push   r15
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe888     140737488349320        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe730     0x7fffffffe730       * rip    0x55555555524d     <main+9>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe760:    0x00007fffffffe840    0x00007fffffffe888
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe738` becomes `0x7fffffffe730`. Then the number `0x555555557db8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe738` and is now `0x7fffffffe730`. `rip` was `0x55555555524b` and is now `0x55555555524d`. The instruction is 2 bytes long (`41 57`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe730`, holds `b8 7d 55 55 55 55 00 00`. As a number that is `0x555555557db8`.

#### Step 6 of 637, line 185: `call Start_Heap`

*begin with one free piece*

```text
(gdb) x/i $rip
=> 0x55555555524d <main+9>:    call   0x555555555150 <Start_Heap.Start_Heap_Write>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe888     140737488349320        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe728     0x7fffffffe728       * rip    0x555555555150     <Start_Heap.Start_H…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe728:    0x0000555555555252    0x0000555555557db8
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555252`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Heap`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe730` and is now `0x7fffffffe728`. `rip` was `0x55555555524d` and is now `0x555555555150`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe728`, holds `52 52 55 55 55 55 00 00`. As a number that is `0x555555555252`.

#### Step 7 of 637, line 64: `lea rax, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x555555555150 <Start_Heap.Start_Heap_Write>:    lea    rax,[rip+0x2ef9]        # 0x555555558050
(gdb) stepi
(gdb) info registers
* rax 0x555555558050     93824992247888         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe888     140737488349320        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe728     0x7fffffffe728       * rip    0x555555555157     <Start_Heap.Start_H…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe728:    0x0000555555555252    0x0000555555557db8
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558050` goes into `rax`. This is the address of `Text+56`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555558050`. `rip` was `0x555555555150` and is now `0x555555555157`. The instruction is 7 bytes long (`48 8d 05 f9 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 637, line 65: `mov qword [rax+Piece.size], SIZE`

*it has all bytes*

```text
(gdb) x/i $rip
=> 0x555555555157 <Start_Heap.Start_Heap_Write+7>:    mov    QWORD PTR [rax],0x100
(gdb) x/8xb 0x555555558050
0x555555558050:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe888     140737488349320        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe728     0x7fffffffe728       * rip    0x55555555515e     <Start_Heap.Start_H…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe728:    0x0000555555555252    0x0000555555557db8
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
(gdb) x/8xb 0x555555558050
0x555555558050:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558050`. That is the address: `0x555555558050`. That is the place that we call `Text+56`. It puts the number 256 (in hex `0x100`) into the memory at `[rax+Piece.size]`. That fills 8 bytes. Before, the memory at `[rax+Piece.size]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515e`. The instruction is 7 bytes long (`48 c7 00 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558050` (`Text+56`) were `00 00 00 00 00 00 00 00` and are now `00 01 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 256 (in hex `0x100`).

#### Step 9 of 637, line 66: `mov qword [rax+Piece.free], 1`

*nobody uses it*

```text
(gdb) x/i $rip
=> 0x55555555515e <Start_Heap.Start_Heap_Write+14>:    mov    QWORD PTR [rax+0x8],0x1
(gdb) x/8xb 0x555555558058
0x555555558058:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe888     140737488349320        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe728     0x7fffffffe728       * rip    0x555555555166     <Start_Heap.Start_H…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe728:    0x0000555555555252    0x0000555555557db8
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
(gdb) x/8xb 0x555555558058
0x555555558058:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558050`. It calculates `rax+0x8` and gets `0x555555558058`. That is the place that we call `Text+64`. It puts the number `1` into the memory at `[rax+Piece.free]`. That fills 8 bytes. Before, the memory at `[rax+Piece.free]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x55555555515e` and is now `0x555555555166`. The instruction is 8 bytes long (`48 c7 40 08 01 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558058` (`Text+64`) were `00 00 00 00 00 00 00 00` and are now `01 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 10 of 637, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555166 <Start_Heap.Start_Heap_Write+22>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe888     140737488349320        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe730     0x7fffffffe730       * rip    0x555555555252     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe760:    0x00007fffffffe840    0x00007fffffffe888
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555252`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe728` and is now `0x7fffffffe730`. `rip` was `0x555555555166` and is now `0x555555555252`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe728`. There stood `52 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 11 of 637, line 186: `call Show_Pieces`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555252 <main+14>:    call   0x5555555551fa <Show_Pieces.Show_Pieces_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe888     140737488349320        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe728     0x7fffffffe728       * rip    0x5555555551fa     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe728:    0x0000555555555257    0x0000555555557db8
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555257`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Pieces`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe730` and is now `0x7fffffffe728`. `rip` was `0x555555555252` and is now `0x5555555551fa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe728`, holds `57 52 55 55 55 55 00 00`. As a number that is `0x555555555257`.

#### Step 12 of 637, line 148: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551fa <Show_Pieces.Show_Pieces_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe888     140737488349320        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x5555555551fb     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe728` becomes `0x7fffffffe720`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe728` and is now `0x7fffffffe720`. `rip` was `0x5555555551fa` and is now `0x5555555551fb`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe720`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 13 of 637, line 149: `lea rbx, [Block]`

*begin with the first piece*

```text
(gdb) x/i $rip
=> 0x5555555551fb <Show_Pieces.Show_Pieces_Push_Registers+1>:    lea    rbx,[rip+0x2e4e]        # 0x555555558050
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe888     140737488349320        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555555202     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558050` goes into `rbx`. This is the address of `Text+56`.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558050`. `rip` was `0x5555555551fb` and is now `0x555555555202`. The instruction is 7 bytes long (`48 8d 1d 4e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 637, line 151: `mov rsi, [rbx+Piece.size]`

*load the size*

```text
(gdb) x/i $rip
=> 0x555555555202 <Show_Pieces.Show_Pieces_Next>:    mov    rsi,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558050
0x555555558050:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
* rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555555205     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558050
0x555555558050:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558050`. That is the address: `0x555555558050`. That is the place that we call `Text+56`. It copies 8 bytes from the memory at `[rbx+Piece.size]` into `rsi`. The number is 256 (in hex `0x100`). Before, `rsi` held `0x7fffffffe888`. That old number is gone now. The memory at `[rbx+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffe888` and is now `0x100`. `rip` was `0x555555555202` and is now `0x555555555205`. The instruction is 3 bytes long (`48 8b 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558050` (`Text+56`): `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

#### Step 15 of 637, line 152: `mov eax, '-'`

*expect a free piece*

```text
(gdb) x/i $rip
=> 0x555555555205 <Show_Pieces.Show_Pieces_Next+3>:    mov    eax,0x2d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x55555555520a     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 45 (in hex `0x2d`) into `eax`. That fills 4 bytes. Before, `eax` held `0x55558050`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558050` and is now `0x2d`. `rip` was `0x555555555205` and is now `0x55555555520a`. The instruction is 5 bytes long (`b8 2d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 637, line 153: `mov r10d, '#'`

*and this for a used one*

```text
(gdb) x/i $rip
=> 0x55555555520a <Show_Pieces.Show_Pieces_Next+8>:    mov    r10d,0x23
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888       * r10 0x23               35                     ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555555210     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 35 (in hex `0x23`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0x23`. `rip` was `0x55555555520a` and is now `0x555555555210`. The instruction is 6 bytes long (`41 ba 23 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 637, line 154: `cmp qword [rbx+Piece.free], 0`

*is it used?*

```text
(gdb) x/i $rip
=> 0x555555555210 <Show_Pieces.Show_Pieces_Next+14>:    cmp    QWORD PTR [rbx+0x8],0x0
(gdb) x/8xb 0x555555558058
0x555555558058:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x23               35                     ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555555215     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558058
0x555555558058:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558050`. It calculates `rbx+0x8` and gets `0x555555558058`. That is the place that we call `Text+64`. `cmp` compares the memory at `[rbx+Piece.free]`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555210` and is now `0x555555555215`. The instruction is 5 bytes long (`48 83 7b 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558058` (`Text+64`): `01 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 18 of 637, line 155: `cmove eax, r10d`

*yes, take the other letter*

```text
(gdb) x/i $rip
=> 0x555555555215 <Show_Pieces.Show_Pieces_Next+19>:    cmove  eax,r10d
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x23               35                     ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555555219     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so it copies nothing and `eax` keeps 45 (in hex `0x2d`).
- **Registers:**  `rip` was `0x555555555215` and is now `0x555555555219`. The instruction is 4 bytes long (`41 0f 44 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 637, line 156: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555219 <Show_Pieces.Show_Pieces_Next+23>:    lea    rdi,[rip+0x2df0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x23               35                     ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe898     140737488349336        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555555220     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555219` and is now `0x555555555220`. The instruction is 7 bytes long (`48 8d 3d f0 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 637, line 157: `mov edx, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555220 <Show_Pieces.Show_Pieces_Next+30>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x23               35                     ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
* rdx 0x2d               45                     r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555555222     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 45 (in hex `0x2d`). Before, `edx` held `0xffffe898` (with a sign that is -5992). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffe898` and is now `0x2d`. `rip` was `0x555555555220` and is now `0x555555555222`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 637, line 158: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555222 <Show_Pieces.Show_Pieces_Next+32>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x23               35                     ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x2d               45                     r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x100              256                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555555224     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 45 (in hex `0x2d`).
- **Registers:**  `rax` was `0x2d` and is now `0x0`. `rip` was `0x555555555222` and is now `0x555555555224`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 637, line 159: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555224 <Show_Pieces.Show_Pieces_Next+34>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                    * r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe888     140737488349320        es     0x0                0
* rsi 0x7fffffffe570     140737488348528        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe540     140737488348480        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555555229     <Show_Pieces.Show_P…   gs_base 0x0                0
* r8  0x7                7                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7`. `rcx` was `0x555555557db8` and is now `0x0`. `rdx` was `0x2d` and is now `0x0`. `rsi` was `0x100` and is now `0x7fffffffe570`. `rdi` was `0x555555558010` and is now `0x7fffffffe540`. `r8` was `0x7ffff7e12680` and is now `0x7`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x23` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555224` and is now `0x555555555229`. The instruction is 5 bytes long (`e8 17 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 637, line 160: `add rbx, [rbx+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x555555555229 <Show_Pieces.Show_Pieces_Next+39>:    add    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558050
0x555555558050:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555558150     93824992248144         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe570     140737488348528        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe540     140737488348480        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x55555555522c     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x555555558050
0x555555558050:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558050`. That is the address: `0x555555558050`. That is the place that we call `Text+56`. `rbx` held `0x555555558050`. The memory at `[rbx+Piece.size]` holds 256 (in hex `0x100`). The processor calculates 0x555555558050 + 256 = 0x555555558150 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558050` and is now `0x555555558150`. `rip` was `0x555555555229` and is now `0x55555555522c`. The instruction is 3 bytes long (`48 03 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558050` (`Text+56`): `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

#### Step 24 of 637, line 161: `lea rax, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x55555555522c <Show_Pieces.Show_Pieces_Next+42>:    lea    rax,[rip+0x2f1d]        # 0x555555558150
(gdb) stepi
(gdb) info registers
* rax 0x555555558150     93824992248144         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558150     93824992248144         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe570     140737488348528        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe540     140737488348480        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555555233     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558150` goes into `rax`. This is the address of `Text+312`.
- **Registers:**  `rax` was `0x7` and is now `0x555555558150`. `rip` was `0x55555555522c` and is now `0x555555555233`. The instruction is 7 bytes long (`48 8d 05 1d 2f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 637, line 162: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555555233 <Show_Pieces.Show_Pieces_Next+49>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558150     93824992248144         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558150     93824992248144         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe570     140737488348528        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe540     140737488348480        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555555236     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555558150`, with `rax`, which holds `0x555555558150`. Secretly it subtracts: 0x555555558150 − 0x555555558150 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555233` and is now `0x555555555236`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 637, line 163: `jb .Show_Pieces_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555236 <Show_Pieces.Show_Pieces_Next+52>:    jb     0x555555555202 <Show_Pieces.Show_Pieces_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558150     93824992248144         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558150     93824992248144         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe570     140737488348528        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe540     140737488348480        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555555238     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555236` and is now `0x555555555238`. The instruction is 2 bytes long (`72 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 637, line 164: `mov edi, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555238 <Show_Pieces.Show_Pieces_Next+54>:    mov    edi,0xa
(gdb) stepi
(gdb) info registers
  rax 0x555555558150     93824992248144         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558150     93824992248144         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x7fffffffe570     140737488348528        r13 0x1                1                      fs     0x0                0
* rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x55555555523d     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe540` (with a sign that is -6848). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe540` and is now `0xa`. `rip` was `0x555555555238` and is now `0x55555555523d`. The instruction is 5 bytes long (`bf 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 637, line 165: `call putchar wrt ..plt`

*end the line*

```text
(gdb) x/i $rip
=> 0x55555555523d <Show_Pieces.Show_Pieces_Next+59>:    call   0x555555555030 <putchar@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555242
(gdb) continue
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558150     93824992248144         r10 0x1010             4112                   ss     0x2b               43
* rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe888     140737488349320        es     0x0                0
* rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe720     0x7fffffffe720       * rip    0x555555555242     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe720:    0x0000000000000000    0x0000555555555257
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555558150` and is now `0xa`. `rcx` was `0x0` and is now `0x7ffff7e14750`. `rdx` was `0x0` and is now `0x7ffff7e14750`. `rsi` was `0x7fffffffe570` and is now `0x555555559018`. `rdi` was `0xa` and is now `0x7ffff7e13580`. `rip` was `0x55555555523d` and is now `0x555555555242`. The instruction is 5 bytes long (`e8 ee fd ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 637, line 167: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555242 <Show_Pieces.Show_Pieces_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe728     0x7fffffffe728       * rip    0x555555555243     <Show_Pieces.Show_P…   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe728:    0x0000555555555257    0x0000555555557db8
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe720` becomes `0x7fffffffe728`.
- **Registers:**  `rbx` was `0x555555558150` and is now `0x0`. `rsp` was `0x7fffffffe720` and is now `0x7fffffffe728`. `rip` was `0x555555555242` and is now `0x555555555243`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe720`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 30 of 637, line 168: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555243 <Show_Pieces.Show_Pieces_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe730     0x7fffffffe730       * rip    0x555555555257     <main+19>           gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe760:    0x00007fffffffe840    0x00007fffffffe888
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555257`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe728` and is now `0x7fffffffe730`. `rip` was `0x555555555243` and is now `0x555555555257`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe728`. There stood `57 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 31 of 637, line 187: `mov edi, 48`

*load the size*

```text
(gdb) x/i $rip
=> 0x555555555257 <main+19>:    mov    edi,0x30
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
* rdi 0x30               48                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe730     0x7fffffffe730       * rip    0x55555555525c     <main+24>           gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe730:    0x0000555555557db8    0x00007ffff7ffd000
0x7fffffffe740:    0x0000000000000001    0x00007fffffffe888
0x7fffffffe750:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe760:    0x00007fffffffe840    0x00007fffffffe888
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 48 (in hex `0x30`) into `edi`. That fills 4 bytes. Before, `edi` held `0xf7e13580`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x30`. `rip` was `0x555555555257` and is now `0x55555555525c`. The instruction is 5 bytes long (`bf 30 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 637, line 188: `call Give`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x55555555525c <main+24>:    call   0x555555555167 <Give.Give_Start>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x30               48                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe728     0x7fffffffe728       * rip    0x555555555167     <Give.Give_Start>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe728:    0x0000555555555261    0x0000555555557db8
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555261`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Give`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe730` and is now `0x7fffffffe728`. `rip` was `0x55555555525c` and is now `0x555555555167`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe728`, holds `61 52 55 55 55 55 00 00`. As a number that is `0x555555555261`.

#### Step 33 of 637, line 79: `lea r10d, [rdi+Piece_size+15]`

*add the header and a rest*

```text
(gdb) x/i $rip
=> 0x555555555167 <Give.Give_Start>:    lea    r10d,[rdi+0x1f]
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x4f               79                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x30               48                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe728     0x7fffffffe728       * rip    0x55555555516b     <Give.Give_Start+4>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe728:    0x0000555555555261    0x0000555555557db8
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rdi` holds 48 (in hex `0x30`). The result 79 (in hex `0x4f`) goes into `r10d`.
- **Registers:**  `r10` was `0x1010` and is now `0x4f`. `rip` was `0x555555555167` and is now `0x55555555516b`. The instruction is 4 bytes long (`44 8d 57 1f`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 637, line 80: `and r10d, ~15`

*round to a multiple of 16*

```text
(gdb) x/i $rip
=> 0x55555555516b <Give.Give_Start+4>:    and    r10d,0xfffffff0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x30               48                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe728     0x7fffffffe728       * rip    0x55555555516f     <Give.Give_Start+8>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe728:    0x0000555555555261    0x0000555555557db8
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0100 1111 first1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0100 0000 result = 64`
- **Registers:**  `r10` was `0x4f` and is now `0x40`. `rip` was `0x55555555516b` and is now `0x55555555516f`. The instruction is 4 bytes long (`41 83 e2 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 637, line 81: `lea rax, [Block]`

*begin with the first piece*

```text
(gdb) x/i $rip
=> 0x55555555516f <Give.Give_Start+8>:    lea    rax,[rip+0x2eda]        # 0x555555558050
(gdb) stepi
(gdb) info registers
* rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x30               48                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe728     0x7fffffffe728       * rip    0x555555555176     <Give.Give_Start+15>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe728:    0x0000555555555261    0x0000555555557db8
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558050` goes into `rax`. This is the address of `Text+56`.
- **Registers:**  `rax` was `0xa` and is now `0x555555558050`. `rip` was `0x55555555516f` and is now `0x555555555176`. The instruction is 7 bytes long (`48 8d 05 da 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 637, line 82: `lea r11, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x555555555176 <Give.Give_Start+15>:    lea    r11,[rip+0x2fd3]        # 0x555555558150
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240      * r11 0x555555558150     93824992248144         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x30               48                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe728     0x7fffffffe728       * rip    0x55555555517d     <Give.Give_Look>    gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe728:    0x0000555555555261    0x0000555555557db8
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558150` goes into `r11`. This is the address of `Text+312`.
- **Registers:**  `r11` was `0x7ffff7e12ac0` and is now `0x555555558150`. `rip` was `0x555555555176` and is now `0x55555555517d`. The instruction is 7 bytes long (`4c 8d 1d d3 2f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 637, line 84: `cmp qword [rax+Piece.free], 0`

*does somebody use it?*

```text
(gdb) x/i $rip
=> 0x55555555517d <Give.Give_Look>:    cmp    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x555555558058
0x555555558058:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558150     93824992248144         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x30               48                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe728     0x7fffffffe728       * rip    0x555555555182     <Give.Give_Look+5>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe728:    0x0000555555555261    0x0000555555557db8
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
(gdb) x/8xb 0x555555558058
0x555555558058:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558050`. It calculates `rax+0x8` and gets `0x555555558058`. That is the place that we call `Text+64`. `cmp` compares the memory at `[rax+Piece.free]`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555182`. The instruction is 5 bytes long (`48 83 78 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558058` (`Text+64`): `01 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 38 of 637, line 85: `je .Give_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x555555555182 <Give.Give_Look+5>:    je     0x555555555189 <Give.Give_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558150     93824992248144         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x30               48                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe728     0x7fffffffe728       * rip    0x555555555184     <Give.Give_Look+7>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe728:    0x0000555555555261    0x0000555555557db8
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555182` and is now `0x555555555184`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 637, line 86: `cmp [rax+Piece.size], r10`

*is it large enough?*

```text
(gdb) x/i $rip
=> 0x555555555184 <Give.Give_Look+7>:    cmp    QWORD PTR [rax],r10
(gdb) x/8xb 0x555555558050
0x555555558050:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x40               64                     ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x555555558150     93824992248144         ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffe888     140737488349320        es     0x0                0
  rsi 0x555555559018     93824992251928         r13 0x1                1                      fs     0x0                0
  rdi 0x30               48                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe800     0x7fffffffe800         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe728     0x7fffffffe728       * rip    0x555555555187     <Give.Give_Look+10>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe728:    0x0000555555555261    0x0000555555557db8
0x7fffffffe738:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe748:    0x00007fffffffe888    0x0000000000000000
0x7fffffffe758:    0x00007ffff7c2a601    0x00007fffffffe840
(gdb) x/8xb 0x555555558050
0x555555558050:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x555555558010
0x555555558010:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x555555558018:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x555555558020:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x555555558030:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558050`. That is the address: `0x555555558050`. That is the place that we call `Text+56`. `cmp` compares the memory at `[rax+Piece.size]`, which holds 256 (in hex `0x100`), with `r10`, which holds 64 (in hex `0x40`). Secretly it subtracts: 256 − 64 = 192. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555184` and is now `0x555555555187`. The instruction is 3 bytes long (`4c 39 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558050` (`Text+56`): `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

**This page shows the steps 26 to 150 of the 623 steps of `pieces`.** You find all of them in the extra book [39-allocator.pdf](../textbook/steps/39-allocator.pdf).

**This page shows the steps 1 to 39 of the 637 steps of `holes`.** You find all of them in the extra book [39-allocator.pdf](../textbook/steps/39-allocator.pdf).

---

## More Programs

The extra book [39-allocator.pdf](../textbook/steps/39-allocator.pdf) shows the steps of the other programs of this chapter, too: `arena` (210), `bestfit` (570), `broken` (16), `fixed` (16), `order` (11), `total` (128).

[Back to Week 53](WEEK053.md)
