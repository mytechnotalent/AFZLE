# Week 14a: Every Line and Every Step in GDB

This is the second notebook of [Week 14](WEEK014.md), *Linux, Memory and Your Program: The Stack, the Heap and Threads*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 13a](../WEEK013/WEEK013a.md) has stopped. There you also find the source code of `where`, and the way into `gdb`.

#### Step 12 of 26, line 75: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555518c <main.main_Room+14>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555804c     93824992247884         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558026     93824992247846         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518e     <main.main_Room+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 22 (in hex `0x16`).
- **Registers:**  `rax` was `0x16` and is now `0x0`. `rip` was `0x55555555518c` and is now `0x55555555518e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 26, line 76: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Room+16>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x555555555193
(gdb) continue
(gdb) info registers
* rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555193     <main.main_Heap>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x16`. `rsi` was `0x55555555804c` and is now `0x7fffffffe801`. `rdi` was `0x555555558026` and is now `0x7fffffffe7d0`. `rip` was `0x55555555518e` and is now `0x555555555193`. The instruction is 5 bytes long (`e8 9d fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 26, line 78: `mov edi, HEAP_BYTES`

*load the number of bytes*

```text
(gdb) x/i $rip
=> 0x555555555193 <main.main_Heap>:    mov    edi,0x40
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555198     <main.main_Heap+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It puts the number 64 (in hex `0x40`) into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7d0` (with a sign that is -6192). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x40`. `rip` was `0x555555555193` and is now `0x555555555198`. The instruction is 5 bytes long (`bf 40 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 26, line 79: `call malloc wrt ..plt`

*get them*

```text
(gdb) x/i $rip
=> 0x555555555198 <main.main_Heap+5>:    call   0x555555555040 <malloc@plt>
(gdb) nexti
(gdb) info registers
* rax 0x55555555a020     93824992256032       * r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                    * r10 0x50               80                     ss     0x2b               43
* rcx 0x55555555a060     93824992256096       * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7ffff7e12b18     140737352117016        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555a010     93824992256016         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519d     <main.main_Heap+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It calls a function that we did not write: `malloc wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x55555555a020`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x16` and is now `0x55555555a020`. `rcx` was `0x0` and is now `0x55555555a060`. `rsi` was `0x7fffffffe801` and is now `0x7ffff7e12b18`. `rdi` was `0x40` and is now `0x55555555a010`. `r9` was `0x0` and is now `0x7ffff7e12ac8`. `r10` was `0xffffffff` and is now `0x50`. `r11` was `0x0` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555198` and is now `0x55555555519d`. The instruction is 5 bytes long (`e8 a3 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 26, line 80: `lea rdi, [Text_Heap]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555519d <main.main_Heap+10>:    lea    rdi,[rip+0x2e8d]        # 0x555555558031
(gdb) stepi
(gdb) info registers
  rax 0x55555555a020     93824992256032         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x50               80                     ss     0x2b               43
  rcx 0x55555555a060     93824992256096         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7ffff7e12b18     140737352117016        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558031     93824992247857         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a4     <main.main_Heap+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558031` goes into `rdi`. This is the address of `Text_Heap`.
- **Registers:**  `rdi` was `0x55555555a010` and is now `0x555555558031`. `rip` was `0x55555555519d` and is now `0x5555555551a4`. The instruction is 7 bytes long (`48 8d 3d 8d 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 26, line 81: `mov rsi, rax`

*load address of the new bytes*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <main.main_Heap+17>:    mov    rsi,rax
(gdb) stepi
(gdb) info registers
  rax 0x55555555a020     93824992256032         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x50               80                     ss     0x2b               43
  rcx 0x55555555a060     93824992256096         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558031     93824992247857         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a7     <main.main_Heap+20>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rsi`. The number is `0x55555555a020`. Before, `rsi` held `0x7ffff7e12b18`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7ffff7e12b18` and is now `0x55555555a020`. `rip` was `0x5555555551a4` and is now `0x5555555551a7`. The instruction is 3 bytes long (`48 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 26, line 82: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551a7 <main.main_Heap+20>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x50               80                     ss     0x2b               43
  rcx 0x55555555a060     93824992256096         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558031     93824992247857         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a9     <main.main_Heap+22>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x5555a020`.
- **Registers:**  `rax` was `0x55555555a020` and is now `0x0`. `rip` was `0x5555555551a7` and is now `0x5555555551a9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 26, line 83: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551a9 <main.main_Heap+22>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 5 at 0x5555555551ae
(gdb) continue
(gdb) info registers
* rax 0x16               22                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0xffffffff         4294967295             ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ae     <main.main_Stack>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x16`. `rcx` was `0x55555555a060` and is now `0x0`. `rsi` was `0x55555555a020` and is now `0x7fffffffe801`. `rdi` was `0x555555558031` and is now `0x7fffffffe7d0`. `r9` was `0x7ffff7e12ac8` and is now `0x0`. `r10` was `0x50` and is now `0xffffffff`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x5555555551a9` and is now `0x5555555551ae`. The instruction is 5 bytes long (`e8 82 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 26, line 85: `lea rdi, [Text_Stack]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ae <main.main_Stack>:    lea    rdi,[rip+0x2e87]        # 0x55555555803c
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555803c     93824992247868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b5     <main.main_Stack+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803c` goes into `rdi`. This is the address of `Text_Stack`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555803c`. `rip` was `0x5555555551ae` and is now `0x5555555551b5`. The instruction is 7 bytes long (`48 8d 3d 87 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 26, line 86: `mov rsi, rsp`

*load address of the stack top*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <main.main_Stack+7>:    mov    rsi,rsp
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe9b0     140737488349616        r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803c     93824992247868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b8     <main.main_Stack+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rsi`. The number is `0x7fffffffe9b0`. Before, `rsi` held `0x7fffffffe801`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x7fffffffe9b0`. `rip` was `0x5555555551b5` and is now `0x5555555551b8`. The instruction is 3 bytes long (`48 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 26, line 87: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551b8 <main.main_Stack+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe9b0     140737488349616        r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803c     93824992247868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ba     <main.main_Stack+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 22 (in hex `0x16`).
- **Registers:**  `rax` was `0x16` and is now `0x0`. `rip` was `0x5555555551b8` and is now `0x5555555551ba`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 26, line 88: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551ba <main.main_Stack+12>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 6 at 0x5555555551bf
(gdb) continue
(gdb) info registers
* rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551bf     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x16`. `rsi` was `0x7fffffffe9b0` and is now `0x7fffffffe801`. `rdi` was `0x55555555803c` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551ba` and is now `0x5555555551bf`. The instruction is 5 bytes long (`e8 71 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 26, line 90: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551bf <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c1     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 22 (in hex `0x16`).
- **Registers:**  `rax` was `0x16` and is now `0x0`. `rip` was `0x5555555551bf` and is now `0x5555555551c1`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 26, line 91: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551c1 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551c5     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555150    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551c1` and is now `0x5555555551c5`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 26 of 26, line 92: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0x6e53715564472241
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551c5` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 12 to 26 of the 26 steps of `where`.** You find all of them in the extra book [11-system.pdf](../textbook/steps/11-system.pdf).

---

[Back to Week 14](WEEK014.md)
