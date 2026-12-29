# Week 70a: Every Line and Every Step in GDB

This is the second notebook of [Week 70](WEEK070.md), *Project: A 2D Game, Chips, Guards and the End*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 69a](../WEEK069/WEEK069a.md) has stopped. There you also find the source code of `clock`, and the way into `gdb`.

#### Step 119 of 636, line 663: `mov r10, rsi`

*keep the address*

```text
(gdb) x/i $rip
=> 0x55555555e8fa <Write_Score.Write_Score_Start+2>:    mov    r10,rsi
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752       * r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e8fd     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
```

- **What:** It copies 8 bytes from `rsi` into `r10`. The number is `0x55555564a68c`. Before, `r10` held `0`. That old number is gone now. `rsi` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x0` and is now `0x55555564a68c`. `rip` was `0x55555555e8fa` and is now `0x55555555e8fd`. The instruction is 3 bytes long (`49 89 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 636, line 664: `mov r11d, 10`

*load the divisor*

```text
(gdb) x/i $rip
=> 0x55555555e8fd <Write_Score.Write_Score_Start+5>:    mov    r11d,0xa
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0x555555646125     93824993222949       * r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e903     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
```

- **What:** It puts the number 10 (in hex `0xa`) into `r11d`. That fills 4 bytes. Before, `r11d` held `0x55646125`. That old number is gone now. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x555555646125` and is now `0xa`. `rip` was `0x55555555e8fd` and is now `0x55555555e903`. The instruction is 6 bytes long (`41 bb 0a 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 636, line 665: `mov ecx, 5`

*begin with the last place*

```text
(gdb) x/i $rip
=> 0x55555555e903 <Write_Score.Write_Score_Start+11>:    mov    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
* rcx 0x5                5                      r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e908     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
```

- **What:** It puts the number `5` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x55646125`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555646125` and is now `0x5`. `rip` was `0x55555555e903` and is now `0x55555555e908`. The instruction is 5 bytes long (`b9 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 636, line 667: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x55555555e908 <Write_Score.Write_Score_Next>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0x5                5                      r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e90a     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555e908` and is now `0x55555555e90a`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 636, line 668: `div r11d`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x55555555e90a <Write_Score.Write_Score_Next+2>:    div    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0x5                5                      r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e90d     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 0. It is divided by `r11d`, which is 10. Division gives two results: 0 : 10 = 0, remainder 0. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rip` was `0x55555555e90a` and is now `0x55555555e90d`. The instruction is 3 bytes long (`41 f7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 636, line 669: `add edx, '0'`

*make it a letter*

```text
(gdb) x/i $rip
=> 0x55555555e90d <Write_Score.Write_Score_Next+5>:    add    edx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0x5                5                      r11 0xa                10                     ds     0x0                0
* rdx 0x30               48                     r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e910     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
```

- **What:** `edx` held `0`. The processor calculates 0 + 48 = 48 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x30`. `rip` was `0x55555555e90d` and is now `0x55555555e910`. The instruction is 3 bytes long (`83 c2 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 636, line 670: `mov [r10+rcx], dl`

*store it*

```text
(gdb) x/i $rip
=> 0x55555555e910 <Write_Score.Write_Score_Next+8>:    mov    BYTE PTR [r10+rcx*1],dl
(gdb) x/1xb 0x55555564a691
0x55555564a691:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0x5                5                      r11 0xa                10                     ds     0x0                0
  rdx 0x30               48                     r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e914     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
(gdb) x/1xb 0x55555564a691
0x55555564a691:    0x30
```

- **What:** First the processor works out the address. `r10` holds `0x55555564a68c` and `rcx` holds `5`. It calculates `r10+rcx` and gets `0x55555564a691`. It copies 1 byte from `dl` into the memory at `[r10+rcx]`. The number is 48 (in hex `0x30`). Before, the memory at `[r10+rcx]` held `0`. That old number is gone now. `dl` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555e910` and is now `0x55555555e914`. The instruction is 4 bytes long (`41 88 14 0a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555564a691` were `00` and are now `30`. The lowest byte stands first.

#### Step 126 of 636, line 671: `dec ecx`

*go one place back*

```text
(gdb) x/i $rip
=> 0x55555555e914 <Write_Score.Write_Score_Next+12>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
* rcx 0x4                4                      r11 0xa                10                     ds     0x0                0
  rdx 0x30               48                     r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e916     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
```

- **What:** `ecx` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `rcx` was `0x5` and is now `0x4`. `rip` was `0x55555555e914` and is now `0x55555555e916`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 636, line 672: `jns .Write_Score_Next`

*repeat until place 0 is written*

```text
(gdb) x/i $rip
=> 0x55555555e916 <Write_Score.Write_Score_Next+14>:    jns    0x55555555e908 <Write_Score.Write_Score_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0x4                4                      r11 0xa                10                     ds     0x0                0
  rdx 0x30               48                     r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e908     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
```

- **What:** It asks the flags: is it true that the result was not below 0? That is so when SF is 0. Right now `SF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Write_Score_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555e916` and is now `0x55555555e908`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 636, line 667: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x55555555e908 <Write_Score.Write_Score_Next>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0x4                4                      r11 0xa                10                     ds     0x0                0
* rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e90a     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 48 (in hex `0x30`).
- **Registers:**  `rdx` was `0x30` and is now `0x0`. `rip` was `0x55555555e908` and is now `0x55555555e90a`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 636, line 668: `div r11d`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x55555555e90a <Write_Score.Write_Score_Next+2>:    div    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0x4                4                      r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e90d     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 0. It is divided by `r11d`, which is 10. Division gives two results: 0 : 10 = 0, remainder 0. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rip` was `0x55555555e90a` and is now `0x55555555e90d`. The instruction is 3 bytes long (`41 f7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 636, line 669: `add edx, '0'`

*make it a letter*

```text
(gdb) x/i $rip
=> 0x55555555e90d <Write_Score.Write_Score_Next+5>:    add    edx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0x4                4                      r11 0xa                10                     ds     0x0                0
* rdx 0x30               48                     r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e910     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
```

- **What:** `edx` held `0`. The processor calculates 0 + 48 = 48 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x30`. `rip` was `0x55555555e90d` and is now `0x55555555e910`. The instruction is 3 bytes long (`83 c2 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 131 of 636, line 670: `mov [r10+rcx], dl`

*store it*

```text
(gdb) x/i $rip
=> 0x55555555e910 <Write_Score.Write_Score_Next+8>:    mov    BYTE PTR [r10+rcx*1],dl
(gdb) x/1xb 0x55555564a690
0x55555564a690:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0x4                4                      r11 0xa                10                     ds     0x0                0
  rdx 0x30               48                     r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e914     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
(gdb) x/1xb 0x55555564a690
0x55555564a690:    0x30
```

- **What:** First the processor works out the address. `r10` holds `0x55555564a68c` and `rcx` holds `4`. It calculates `r10+rcx` and gets `0x55555564a690`. It copies 1 byte from `dl` into the memory at `[r10+rcx]`. The number is 48 (in hex `0x30`). Before, the memory at `[r10+rcx]` held `0`. That old number is gone now. `dl` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555e910` and is now `0x55555555e914`. The instruction is 4 bytes long (`41 88 14 0a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555564a690` were `00` and are now `30`. The lowest byte stands first.

#### Step 132 of 636, line 671: `dec ecx`

*go one place back*

```text
(gdb) x/i $rip
=> 0x55555555e914 <Write_Score.Write_Score_Next+12>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
* rcx 0x3                3                      r11 0xa                10                     ds     0x0                0
  rdx 0x30               48                     r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e916     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
```

- **What:** `ecx` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `rcx` was `0x4` and is now `0x3`. `rip` was `0x55555555e914` and is now `0x55555555e916`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 636, line 672: `jns .Write_Score_Next`

*repeat until place 0 is written*

```text
(gdb) x/i $rip
=> 0x55555555e916 <Write_Score.Write_Score_Next+14>:    jns    0x55555555e908 <Write_Score.Write_Score_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0x3                3                      r11 0xa                10                     ds     0x0                0
  rdx 0x30               48                     r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe078     0x7fffffffe078       * rip    0x55555555e908     <Write_Score.Write_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe078:    0x000055555555e9ba    0x000055555564a6b0
0x7fffffffe088:    0x000055555555e96e    0x00007ffff7ffd000
0x7fffffffe098:    0x00007fffffffe1e8    0x0000000000000000
0x7fffffffe0a8:    0x000055555555ea81    0x0000000000000000
```

- **What:** It asks the flags: is it true that the result was not below 0? That is so when SF is 0. Right now `SF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Write_Score_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555e916` and is now `0x55555555e908`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main-291
(gdb) continue
```

#### Step 134 of 636, line 673: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555e918 <Write_Score.Write_Score_Next+16>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0xffffffff         4294967295             r11 0xa                10                     ds     0x0                0
  rdx 0x30               48                     r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555e9ba     <Draw_Top.Draw_Top_…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555e9ba`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe078` and is now `0x7fffffffe080`. `rip` was `0x55555555e918` and is now `0x55555555e9ba`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe078`. There stood `ba e9 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 135 of 636, line 738: `lea rdi, [Digits]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x55555555e9ba <Draw_Top.Draw_Top_Push_Registers+19>:    lea    rdi,[rip+0xebccb]        # 0x55555564a68c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0xffffffff         4294967295             r11 0xa                10                     ds     0x0                0
  rdx 0x30               48                     r12 0x0                0                      es     0x0                0
  rsi 0x55555564a68c     93824993240716         r13 0x1                1                      fs     0x0                0
* rdi 0x55555564a68c     93824993240716         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555e9c1     <Draw_Top.Draw_Top_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555564a68c` goes into `rdi`.
- **Registers:**  `rdi` was `0x0` and is now `0x55555564a68c`. `rip` was `0x55555555e9ba` and is now `0x55555555e9c1`. The instruction is 7 bytes long (`48 8d 3d cb bc 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 636, line 739: `mov esi, 16`

*column*

```text
(gdb) x/i $rip
=> 0x55555555e9c1 <Draw_Top.Draw_Top_Push_Registers+26>:    mov    esi,0x10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0xffffffff         4294967295             r11 0xa                10                     ds     0x0                0
  rdx 0x30               48                     r12 0x0                0                      es     0x0                0
* rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555564a68c     93824993240716         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555e9c6     <Draw_Top.Draw_Top_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** It puts the number 16 (in hex `0x10`) into `esi`. That fills 4 bytes. Before, `esi` held `0x5564a68c`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x55555564a68c` and is now `0x10`. `rip` was `0x55555555e9c1` and is now `0x55555555e9c6`. The instruction is 5 bytes long (`be 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 636, line 740: `mov edx, 16`

*row*

```text
(gdb) x/i $rip
=> 0x55555555e9c6 <Draw_Top.Draw_Top_Push_Registers+31>:    mov    edx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0xffffffff         4294967295             r11 0xa                10                     ds     0x0                0
* rdx 0x10               16                     r12 0x0                0                      es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555564a68c     93824993240716         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555e9cb     <Draw_Top.Draw_Top_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** It puts the number 16 (in hex `0x10`) into `edx`. That fills 4 bytes. Before, `edx` held 48 (in hex `0x30`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x30` and is now `0x10`. `rip` was `0x55555555e9c6` and is now `0x55555555e9cb`. The instruction is 5 bytes long (`ba 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 636, line 741: `mov ecx, 20`

*size of the letters*

```text
(gdb) x/i $rip
=> 0x55555555e9cb <Draw_Top.Draw_Top_Push_Registers+36>:    mov    ecx,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
* rcx 0x14               20                     r11 0xa                10                     ds     0x0                0
  rdx 0x10               16                     r12 0x0                0                      es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555564a68c     93824993240716         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555e9d0     <Draw_Top.Draw_Top_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** It puts the number 20 (in hex `0x14`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0xffffffff` (with a sign that is -1). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0xffffffff` and is now `0x14`. `rip` was `0x55555555e9cb` and is now `0x55555555e9d0`. The instruction is 5 bytes long (`b9 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 636, line 742: `mov r8d, GOLD`

*color*

```text
(gdb) x/i $rip
=> 0x55555555e9d0 <Draw_Top.Draw_Top_Push_Registers+41>:    mov    r8d,0xff32befa
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0x55555564a68c     93824993240716         ss     0x2b               43
  rcx 0x14               20                     r11 0xa                10                     ds     0x0                0
  rdx 0x10               16                     r12 0x0                0                      es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555564a68c     93824993240716         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555e9d6     <Draw_Top.Draw_Top_…   gs_base 0x0                0
* r8  0xff32befa         4281515770             eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** It puts the number `0xff32befa` into `r8d`. That fills 4 bytes. Before, `r8d` held `1`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff32befa`. `rip` was `0x55555555e9d0` and is now `0x55555555e9d6`. The instruction is 6 bytes long (`41 b8 fa be 32 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 140 of 636, line 743: `call DrawText wrt ..plt`

*draw the text*

```text
(gdb) x/i $rip
=> 0x55555555e9d6 <Draw_Top.Draw_Top_Push_Registers+47>:    call   0x5555555bb320 <DrawText>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x5555576bda70     93825027267184         cs     0x33               51
  rbx 0x55555564a6b0     93824993240752       * r10 0xff32befa         4281515770             ss     0x2b               43
* rcx 0x0                0                      r11 0xa                10                     ds     0x0                0
* rdx 0x555557d897b0     93825034393520         r12 0x0                0                      es     0x0                0
* rsi 0x555557d8f450     93825034417232         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651788     93824993269640         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555e9db     <Draw_Top.Draw_Top_…   gs_base 0x0                0
* r8  0x555557df0d10     93825034816784       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42900000, 0x0, 0x0, 0x0}, v2_double = {0x42900000, 0x0}, v16_int8 = {0x0, 0x0, 0x90, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42900000, 0x0, 0x0, 0x0}, v2_int64 = {0x42900000, 0x0}, uint128 = 0x42900000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41800000, 0x0, 0x0, 0x0}, v2_double = {0x41800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41800000, 0x0, 0x0, 0x0}, v2_int64 = {0x41800000, 0x0}, uint128 = 0x41800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_double = {0xbf7fef9d, 0x0}, v16_int8 = {0x9d, 0xef, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fef9d, 0x0}, uint128 = 0xbf7fef9d}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3db00000, 0x0, 0x0, 0x0}, v2_double = {0x3db00000, 0x0}, v16_int8 = {0x0, 0x0, 0xb0, 0x3d, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3db00000, 0x0, 0x0, 0x0}, v2_int64 = {0x3db00000, 0x0}, uint128 = 0x3db00000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x42ac, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42ac, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42ac0000, 0x0, 0x0, 0x0}, v2_double = {0x42ac0000, 0x0}, v16_int8 = {0x0, 0x0, 0xac, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42ac, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42ac0000, 0x0, 0x0, 0x0}, v2_int64 = {0x42ac0000, 0x0}, uint128 = 0x42ac0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x42ac, 0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42ac, 0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42ac0000, 0x41a00000, 0x0, 0x0}, v2_double = {0x41a0000042ac0000, 0x0}, v16_int8 = {0x0, 0x0, 0xac, 0x42, 0x0, 0x0, 0xa0, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x42ac, 0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42ac0000, 0x41a00000, 0x0, 0x0}, v2_int64 = {0x41a0000042ac0000, 0x0}, uint128 = 0x41a0000042ac0000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x4298, 0x0, 0x4180, 0x0, 0x0, 0x0, 0x4180}, v8_half = {0x0, 0x4298, 0x0, 0x4180, 0x0, 0x0, 0x0, 0x4180}, v4_float = {0x42980000, 0x41800000, 0x0, 0x41800000}, v2_double = {0x4180000042980000, 0x4180000000000000}, v16_int8 = {0x0, 0x0, 0x98, 0x42, 0x0, 0x0, 0x80, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x41}, v8_int16 = {0x0, 0x4298, 0x0, 0x4180, 0x0, 0x0, 0x0, 0x4180}, v4_int32 = {0x42980000, 0x41800000, 0x0, 0x41800000}, v2_int64 = {0x4180000042980000, 0x4180000000000000}, uint128 = 0x41800000000000004180000042980000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0}, v8_half = {0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0}, v4_float = {0x41a00000, 0x41a00000, 0x41a00000, 0x41a00000}, v2_double = {0x41a0000041a00000, 0x41a0000041a00000}, v16_int8 = {0x0, 0x0, 0xa0, 0x41, 0x0, 0x0, 0xa0, 0x41, 0x0, 0x0, 0xa0, 0x41, 0x0, 0x0, 0xa0, 0x41}, v8_int16 = {0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0}, v4_int32 = {0x41a00000, 0x41a00000, 0x41a00000, 0x41a00000}, v2_int64 = {0x41a0000041a00000, 0x41a0000041a00000}, uint128 = 0x41a0000041a0000041a0000041a00000}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x4120, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x4120, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x41200000, 0x0, 0x0}, v2_double = {0x4120000040a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0, 0x0, 0x20, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x40a0, 0x0, 0x4120, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x41200000, 0x0, 0x0}, v2_int64 = {0x4120000040a00000, 0x0}, uint128 = 0x4120000040a00000}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41200000, 0x0, 0x0, 0x0}, v2_double = {0x41200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41200000, 0x0, 0x0, 0x0}, v2_int64 = {0x41200000, 0x0}, uint128 = 0x41200000}
```

- **What:** It calls a function that we did not write: `DrawText wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x14` and is now `0x0`. `rdx` was `0x10` and is now `0x555557d897b0`. `rsi` was `0x10` and is now `0x555557d8f450`. `rdi` was `0x55555564a68c` and is now `0x555555651788`. `r8` was `0xff32befa` and is now `0x555557df0d10`. `r9` was `0x1` and is now `0x5555576bda70`. `r10` was `0x55555564a68c` and is now `0xff32befa`. `rip` was `0x55555555e9d6` and is now `0x55555555e9db`. The instruction is 5 bytes long (`e8 45 c9 05 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 141 of 636, line 744: `movss xmm0, [Rest]`

*load the time that is left*

```text
(gdb) x/i $rip
=> 0x55555555e9db <Draw_Top.Draw_Top_Push_Registers+52>:    movss  xmm0,DWORD PTR [rip+0xebd65]        # 0x55555564a748
(gdb) x/4xb 0x55555564a748
0x55555564a748:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555576bda70     93825027267184         cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0xff32befa         4281515770             ss     0x2b               43
  rcx 0x0                0                      r11 0xa                10                     ds     0x0                0
  rdx 0x555557d897b0     93825034393520         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8f450     93825034417232         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651788     93824993269640         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555e9e3     <Draw_Top.Draw_Top_…   gs_base 0x0                0
  r8  0x555557df0d10     93825034816784       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
(gdb) x/4xb 0x55555564a748
0x55555564a748:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555564a748`. It copies one float, 4 bytes, from the memory at `[Rest]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x55555555e9db` and is now `0x55555555e9e3`. The instruction is 8 bytes long (`f3 0f 10 05 65 bd 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555564a748`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 142 of 636, line 745: `mulss xmm0, [Pixels]`

*make pixels out of it*

```text
(gdb) x/i $rip
=> 0x55555555e9e3 <Draw_Top.Draw_Top_Push_Registers+60>:    mulss  xmm0,DWORD PTR [rip+0xe77a8]        # 0x555555646193
(gdb) x/4xb 0x555555646193
0x555555646193:    0x00    0x00    0x20    0x41
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555576bda70     93825027267184         cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0xff32befa         4281515770             ss     0x2b               43
  rcx 0x0                0                      r11 0xa                10                     ds     0x0                0
  rdx 0x555557d897b0     93825034393520         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8f450     93825034417232         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651788     93824993269640         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555e9eb     <Draw_Top.Draw_Top_…   gs_base 0x0                0
  r8  0x555557df0d10     93825034816784         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
(gdb) x/4xb 0x555555646193
0x555555646193:    0x00    0x00    0x20    0x41
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646193`. That is the place that we call `Pixels`. It calculates with the lowest float of each register: 0 × 10 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555e9e3` and is now `0x55555555e9eb`. The instruction is 8 bytes long (`f3 0f 59 05 a8 77 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646193` (`Pixels`): `00 00 20 41`. The lowest byte stands first. Reading does not change them. As a float that is 10.

#### Step 143 of 636, line 746: `cvttss2si edx, xmm0`

*the width of the bar*

```text
(gdb) x/i $rip
=> 0x55555555e9eb <Draw_Top.Draw_Top_Push_Registers+68>:    cvttss2si edx,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555576bda70     93825027267184         cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0xff32befa         4281515770             ss     0x2b               43
  rcx 0x0                0                      r11 0xa                10                     ds     0x0                0
* rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x555557d8f450     93825034417232         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651788     93824993269640         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555e9ef     <Draw_Top.Draw_Top_…   gs_base 0x0                0
  r8  0x555557df0d10     93825034816784         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It makes a whole number from the float 0. Everything behind the point is cut off, and `edx` becomes 0.
- **Registers:**  `rdx` was `0x555557d897b0` and is now `0x0`. `rip` was `0x55555555e9eb` and is now `0x55555555e9ef`. The instruction is 4 bytes long (`f3 0f 2c d0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 636, line 747: `mov edi, 20`

*load the left edge*

```text
(gdb) x/i $rip
=> 0x55555555e9ef <Draw_Top.Draw_Top_Push_Registers+72>:    mov    edi,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555576bda70     93825027267184         cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0xff32befa         4281515770             ss     0x2b               43
  rcx 0x0                0                      r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x555557d8f450     93825034417232         r13 0x1                1                      fs     0x0                0
* rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555e9f4     <Draw_Top.Draw_Top_…   gs_base 0x0                0
  r8  0x555557df0d10     93825034816784         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** It puts the number 20 (in hex `0x14`) into `edi`. That fills 4 bytes. Before, `edi` held `0x55651788`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555651788` and is now `0x14`. `rip` was `0x55555555e9ef` and is now `0x55555555e9f4`. The instruction is 5 bytes long (`bf 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 145 of 636, line 748: `mov esi, 42`

*load the top edge*

```text
(gdb) x/i $rip
=> 0x55555555e9f4 <Draw_Top.Draw_Top_Push_Registers+77>:    mov    esi,0x2a
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555576bda70     93825027267184         cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0xff32befa         4281515770             ss     0x2b               43
  rcx 0x0                0                      r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555e9f9     <Draw_Top.Draw_Top_…   gs_base 0x0                0
  r8  0x555557df0d10     93825034816784         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** It puts the number 42 (in hex `0x2a`) into `esi`. That fills 4 bytes. Before, `esi` held `0x57d8f450`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x555557d8f450` and is now `0x2a`. `rip` was `0x55555555e9f4` and is now `0x55555555e9f9`. The instruction is 5 bytes long (`be 2a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 636, line 749: `mov ecx, 4`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e9f9 <Draw_Top.Draw_Top_Push_Registers+82>:    mov    ecx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555576bda70     93825027267184         cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0xff32befa         4281515770             ss     0x2b               43
* rcx 0x4                4                      r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555e9fe     <Draw_Top.Draw_Top_…   gs_base 0x0                0
  r8  0x555557df0d10     93825034816784         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** It puts the number `4` into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x4`. `rip` was `0x55555555e9f9` and is now `0x55555555e9fe`. The instruction is 5 bytes long (`b9 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 636, line 750: `mov r8d, GOLD`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e9fe <Draw_Top.Draw_Top_Push_Registers+87>:    mov    r8d,0xff32befa
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555576bda70     93825027267184         cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0xff32befa         4281515770             ss     0x2b               43
  rcx 0x4                4                      r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
  rdi 0x14               20                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555ea04     <Draw_Top.Draw_Top_…   gs_base 0x0                0
* r8  0xff32befa         4281515770             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** It puts the number `0xff32befa` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x57df0d10`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x555557df0d10` and is now `0xff32befa`. `rip` was `0x55555555e9fe` and is now `0x55555555ea04`. The instruction is 6 bytes long (`41 b8 fa be 32 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 636, line 751: `call DrawRectangle wrt ..plt`

*draw the time*

```text
(gdb) x/i $rip
=> 0x55555555ea04 <Draw_Top.Draw_Top_Push_Registers+93>:    call   0x5555555a08f0 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x5555576bda70     93825027267184         cs     0x33               51
  rbx 0x55555564a6b0     93824993240752         r10 0xff32befa         4281515770             ss     0x2b               43
* rcx 0x0                0                      r11 0xa                10                     ds     0x0                0
* rdx 0x555557d8f450     93825034417232         r12 0x0                0                      es     0x0                0
* rsi 0x555557d8f450     93825034417232         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651788     93824993269640         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555ea09     <Draw_Top.Draw_Top_…   gs_base 0x0                0
* r8  0x555557df0d10     93825034816784       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe90f, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe90f, 0x0}, v16_int8 = {0xf, 0xe9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe90f, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe90f, 0x0}, uint128 = 0xbf7fe90f}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4228, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4228, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42280000, 0x0, 0x0, 0x0}, v2_double = {0x42280000, 0x0}, v16_int8 = {0x0, 0x0, 0x28, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4228, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42280000, 0x0, 0x0, 0x0}, v2_int64 = {0x42280000, 0x0}, uint128 = 0x42280000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fec56, 0x0, 0x0, 0x0}, v2_double = {0xbf7fec56, 0x0}, v16_int8 = {0x56, 0xec, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fec56, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fec56, 0x0}, uint128 = 0xbf7fec56}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x0, 0x0, 0x0}, v2_double = {0x40000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x0, 0x0, 0x0}, v2_int64 = {0x40000000, 0x0}, uint128 = 0x40000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x4238, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4238, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42380000, 0x0, 0x0, 0x0}, v2_double = {0x42380000, 0x0}, v16_int8 = {0x0, 0x0, 0x38, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4238, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42380000, 0x0, 0x0, 0x0}, v2_int64 = {0x42380000, 0x0}, uint128 = 0x42380000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eb80000, 0x0, 0x0, 0x0}, v2_double = {0x3eb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3eb80000, 0x0}, uint128 = 0x3eb80000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x41a0, 0x0, 0x4228, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41a0, 0x0, 0x4228, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41a00000, 0x42280000, 0x0, 0x0}, v2_double = {0x4228000041a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x41, 0x0, 0x0, 0x28, 0x42, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x41a0, 0x0, 0x4228, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41a00000, 0x42280000, 0x0, 0x0}, v2_int64 = {0x4228000041a00000, 0x0}, uint128 = 0x4228000041a00000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x4238, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v8_half = {0x0, 0x4238, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v4_float = {0x42380000, 0x40800000, 0x40800000, 0x40800000}, v2_double = {0x4080000042380000, 0x4080000040800000}, v16_int8 = {0x0, 0x0, 0x38, 0x42, 0x0, 0x0, 0x80, 0x40, 0x0, 0x0, 0x80, 0x40, 0x0, 0x0, 0x80, 0x40}, v8_int16 = {0x0, 0x4238, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v4_int32 = {0x42380000, 0x40800000, 0x40800000, 0x40800000}, v2_int64 = {0x4080000042380000, 0x4080000040800000}, uint128 = 0x40800000408000004080000042380000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x4` and is now `0x0`. `rdx` was `0x0` and is now `0x555557d8f450`. `rsi` was `0x2a` and is now `0x555557d8f450`. `rdi` was `0x14` and is now `0x555555651788`. `r8` was `0xff32befa` and is now `0x555557df0d10`. `rip` was `0x55555555ea04` and is now `0x55555555ea09`. The instruction is 5 bytes long (`e8 e7 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 149 of 636, line 752: `mov ebx, [Lives]`

*load the lives*

```text
(gdb) x/i $rip
=> 0x55555555ea09 <Draw_Top.Draw_Top_Push_Registers+98>:    mov    ebx,DWORD PTR [rip+0xebd29]        # 0x55555564a738
(gdb) x/4xb 0x55555564a738
0x55555564a738:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555576bda70     93825027267184         cs     0x33               51
* rbx 0x0                0                      r10 0xff32befa         4281515770             ss     0x2b               43
  rcx 0x0                0                      r11 0xa                10                     ds     0x0                0
  rdx 0x555557d8f450     93825034417232         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8f450     93825034417232         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651788     93824993269640         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555ea0f     <Draw_Top.Draw_Top_…   gs_base 0x0                0
  r8  0x555557df0d10     93825034816784       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
(gdb) x/4xb 0x55555564a738
0x55555564a738:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555564a738`. It copies 4 bytes from the memory at `[Lives]` into `ebx`. The number is `0`. Before, `ebx` held `0x5564a6b0`. That old number is gone now. The memory at `[Lives]` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x55555564a6b0` and is now `0x0`. `rip` was `0x55555555ea09` and is now `0x55555555ea0f`. The instruction is 6 bytes long (`8b 1d 29 bd 0e 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555564a738`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 150 of 636, line 754: `dec ebx`

*one life less*

```text
(gdb) x/i $rip
=> 0x55555555ea0f <Draw_Top.Draw_Top_Next>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555576bda70     93825027267184         cs     0x33               51
* rbx 0xffffffff         4294967295             r10 0xff32befa         4281515770             ss     0x2b               43
  rcx 0x0                0                      r11 0xa                10                     ds     0x0                0
  rdx 0x555557d8f450     93825034417232         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8f450     93825034417232         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651788     93824993269640         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe160     0x7fffffffe160         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe080     0x7fffffffe080       * rip    0x55555555ea11     <Draw_Top.Draw_Top_…   gs_base 0x0                0
  r8  0x555557df0d10     93825034816784       * eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe080:    0x000055555564a6b0    0x000055555555e96e
0x7fffffffe090:    0x00007ffff7ffd000    0x00007fffffffe1e8
0x7fffffffe0a0:    0x0000000000000000    0x000055555555ea81
0x7fffffffe0b0:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** `ebx` held `0`. `dec` subtracts 1, and now it holds `0xffffffff` (with a sign that is -1).
- **Registers:**  `rbx` was `0x0` and is now `0xffffffff`. `rip` was `0x55555555ea0f` and is now `0x55555555ea11`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `game.asm`: the source code

```nasm
;
; FILE: game.asm
;
; DESCRIPTION:
; Data Run: get all the chips and leave.
; Letters make the map. The player collects the chips, avoids the
; guards and leaves through the exit.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern DrawText                                                 ; draws text
extern EndDrawing                                               ; shows the finished picture
extern GetFrameTime                                             ; gives the time of one picture
extern InitWindow                                               ; opens a window
extern IsKeyDown                                                ; asks if a key is held down
extern IsKeyPressed                                             ; asks if a key was just pressed
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green
RED                           equ 0xFF3C28E6                    ; warning red
GOLD                          equ 0xFF32BEFA                    ; warm yellow
WHITE                         equ 0xFFEEF0EB                    ; nearly white
GRAY                          equ 0xFF5A5446                    ; dark gray
DARK                          equ 0xFF2D2A23                    ; nearly invisible
LEFT                          equ 263                           ; number of the key
RIGHT                         equ 262                           ; number of the key
UP                            equ 265                           ; number of the key
DOWN                          equ 264                           ; number of the key
SPACE                         equ 32                            ; number of the key
TILE                          equ 32                            ; pixels of one tile
COLUMNS                       equ 20                            ; tiles in one row
ROWS                          equ 11                            ; rows of the map
TOP                           equ 48                            ; pixels above the map
SIZE                          equ 22                            ; pixels of player and guards
MARGIN                        equ 5                             ; free pixels around them in a tile

TITLE                         equ 0                             ; the game waits for the start
PLAY                          equ 1                             ; the game runs
WON                           equ 2                             ; the player has won
LOST                          equ 3                             ; the player has lost
MOST                          equ 8                             ; places for guards

struc Look                                                      ; how a letter of the map looks
.letter:
  resd      1                                                   ; the letter
.gap:
  resd      1                                                   ; free pixels at each side
.color:
  resd      1                                                   ; color
endstruc

struc Guard                                                     ; one guard
.place:
  resd      2                                                   ; column and row
.axis:
  resd      1                                                   ; 0 to the side, 1 up and down
.way:
  resd      1                                                   ; 1.0 forward, -1.0 back
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Data Run", 0                                       ; title of the window
Level:
  db        "####################"                              ; row 0
  db        "#P..#....o...#....o#"                              ; row 1
  db        "#.#.#.####.#.#.##.##"                              ; row 2
  db        "#.#...#o...#...#...#"                              ; row 3
  db        "#.#####.##.#####.#.#"                              ; row 4
  db        "#...h.........h..#o#"                              ; row 5
  db        "#.###.####.###.##..#"                              ; row 6
  db        "#o#...#...v#...#...#"                              ; row 7
  db        "###.#.#.##.#.#.#.#.#"                              ; row 8
  db        "#...#o..#o...#...#E#"                              ; row 9
  db        "####################"                              ; row 10
Looks:
  dd        '#', 1, GRAY                                        ; wall
  dd        'o', 12, GOLD                                       ; chip with data
  dd        'E', 4, DARK                                        ; exit, closed
  dd        'O', 4, WHITE                                       ; exit, open
Looks_End:
Messages:
  dq        Text_Title, 0, Text_Won, Text_Lost                  ; one text per state
Text_Title:
  db        "DATA RUN - PRESS SPACE", 0                         ; before the game
Text_Won:
  db        "YOU GOT IT ALL", 0                                 ; after a win
Text_Lost:
  db        "THEY CAUGHT YOU", 0                                ; after the last life
Speed:
  dd        120.0                                               ; the player, pixels per second
Time_Most:
  dd        0.05                                                ; longest time of one picture
Guard_Speed:
  dd        90.0                                                ; the guards, pixels per second
Touch:
  dd        400.0                                               ; 20 pixels, as a square
State:
  dd        TITLE                                               ; what the game is doing

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Map:
  resb      COLUMNS*ROWS                                        ; the level while it is played
Digits:
  resb      8                                                   ; text of the points, and the 0
  alignb    8                                                   ; begin at a multiple of 8
Exit:
  resq      1                                                   ; address of the exit in the map
Player:
  resd      2                                                   ; column and row
Start:
  resd      2                                                   ; where the player begins
Guards:
  resb      MOST*Guard_size                                     ; all guards
Guard_Count:
  resd      1                                                   ; how many guards there are
Score:
  resd      1                                                   ; the points
Lives:
  resd      1                                                   ; how many lives are left
Chips:
  resd      1                                                   ; how many chips are left
Time:
  resd      1                                                   ; seconds since the last picture
Step:
  resd      1                                                   ; the way that somebody tries to go

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Begins a new game.
;
; @details The level is copied, so the original stays as it is.
;
; @param   None
; @retval  None
;
Start_Game:
.Start_Game_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       dword [Score], 0                                    ; no points yet
  mov       dword [Lives], 3                                    ; three lives
  mov       dword [Chips], 0                                    ; they are counted now
  mov       dword [Guard_Count], 0                              ; no guard yet
  mov       dword [State], PLAY                                 ; the game runs
  xor       ebx, ebx                                            ; begin with letter 0
.Start_Game_Next:
  lea       r10, [Level]                                        ; load address of the level
  mov       edi, ebx                                            ; load the number of the tile
  movzx     esi, byte [r10+rbx]                                 ; load the letter
  call      Put_Letter                                          ; put it into the map
  inc       ebx                                                 ; go to the next one
  cmp       ebx, COLUMNS*ROWS                                   ; compare with the count
  jl        .Start_Game_Next                                    ; repeat for all
.Start_Game_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts one letter of the level into the map.
;
; @details The player and the guards become things that can move.
;
; @param   edi  number of the tile
; @param   esi  the letter
; @retval  None
;
Put_Letter:
.Put_Letter_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       r10d, edi                                           ; keep the number
  mov       r11d, esi                                           ; keep the letter
  lea       rbx, [Map]                                          ; load address of the map
  add       rbx, r10                                            ; address of the tile
  mov       byte [rbx], '.'                                     ; expect an empty tile
  mov       eax, r10d                                           ; load the number
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, COLUMNS                                        ; load the tiles of a row
  div       ecx                                                 ; eax is the row, edx the column
  imul      edx, edx, TILE                                      ; column in pixels
  add       edx, MARGIN                                         ; in the middle of the tile
  cvtsi2ss  xmm0, edx                                           ; make it a float
  imul      eax, eax, TILE                                      ; row in pixels
  add       eax, MARGIN                                         ; in the middle of the tile
  cvtsi2ss  xmm1, eax                                           ; make it a float
  cmp       r11d, 'P'                                           ; is it the player?
  je        .Put_Letter_Player                                  ; yes, go there
  cmp       r11d, 'h'                                           ; a guard that walks to the side?
  je        .Put_Letter_Guard                                   ; yes, go there
  cmp       r11d, 'v'                                           ; a guard that walks up and down?
  je        .Put_Letter_Guard                                   ; yes, go there
  mov       [rbx], r11b                                         ; no, keep the letter
  cmp       r11d, 'E'                                           ; is it the exit?
  jne       .Put_Letter_Chip                                    ; no, ask the next question
  mov       [Exit], rbx                                         ; keep its address
.Put_Letter_Chip:
  cmp       r11d, 'o'                                           ; is it a chip?
  jne       .Put_Letter_Pop_Registers                           ; no, done
  inc       dword [Chips]                                       ; one more to collect
  jmp       .Put_Letter_Pop_Registers                           ; done
.Put_Letter_Player:
  movss     [Player], xmm0                                      ; the player stands here
  movss     [Player+4], xmm1                                    ; keep the row, too
  mov       rax, [Player]                                       ; load both numbers at once
  mov       [Start], rax                                        ; keep the place for later
  jmp       .Put_Letter_Pop_Registers                           ; done
.Put_Letter_Guard:
  mov       eax, [Guard_Count]                                  ; load the number of guards
  inc       dword [Guard_Count]                                 ; one more
  imul      eax, eax, Guard_size                                ; the distance in the list
  lea       rbx, [Guards]                                       ; load address of the list
  add       rbx, rax                                            ; address of the new guard
  movss     [rbx+Guard.place], xmm0                             ; store the column
  movss     [rbx+Guard.place+4], xmm1                           ; store the row
  xor       eax, eax                                            ; expect axis 0
  cmp       r11d, 'v'                                           ; does it walk up and down?
  sete      al                                                  ; then it is axis 1
  mov       [rbx+Guard.axis], eax                               ; store the axis
  mov       dword [rbx+Guard.way], __?float32?__(1.0)           ; forward
.Put_Letter_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Turns two keys into a direction.
;
; @details If both are held, they cancel each other.
;
; @param   edi  key for back
; @param   esi  key for forward
; @retval  xmm0  -1, 0 or 1
;
Read_Axis:
.Read_Axis_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       ebx, esi                                            ; keep the second key
  call      IsKeyDown wrt ..plt                                 ; is the first key down?
  movzx     r12d, al                                            ; keep the answer, 0 or 1
  mov       edi, ebx                                            ; load the second key
  call      IsKeyDown wrt ..plt                                 ; is it down?
  movzx     eax, al                                             ; make it a dword
  sub       eax, r12d                                           ; forward minus back
  cvtsi2ss  xmm0, eax                                           ; make it a float
.Read_Axis_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Finds the letter at a place of the map.
;
; @details Dividing by 32 is a shift by 5 bits.
;
; @param   edi  column in pixels
; @param   esi  row in pixels
; @retval  rax  address of the letter
;
Find_Tile:
.Find_Tile_Calculate:
  shr       edi, 5                                              ; column in tiles
  shr       esi, 5                                              ; row in tiles
  imul      esi, esi, COLUMNS                                   ; tiles in all rows above
  add       esi, edi                                            ; add the column
  lea       rax, [Map]                                          ; load address of the map
  add       rax, rsi                                            ; address of the letter
  ret                                                           ; return to caller

;
; @brief   Asks if a player or a guard can stand at a place.
;
; @details No corner of the box may be in a wall.
;
; @param   rdi  address of the place
; @retval  eax  1 if it is free
;
Is_Free:
.Is_Free_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       rbx, rdi                                            ; keep the address
  xor       r12d, r12d                                          ; begin with corner 0
.Is_Free_Next:
  cvttss2si edi, [rbx]                                          ; load the column
  cvttss2si esi, [rbx+4]                                        ; load the row
  test      r12d, 1                                             ; is it a corner on the right?
  jz        .Is_Free_Row                                        ; no, go on
  add       edi, SIZE-1                                         ; yes, go to the right edge
.Is_Free_Row:
  test      r12d, 2                                             ; is it a lower corner?
  jz        .Is_Free_Look                                       ; no, go on
  add       esi, SIZE-1                                         ; yes, go to the lower edge
.Is_Free_Look:
  call      Find_Tile                                           ; which letter is there?
  cmp       byte [rax], '#'                                     ; is it a wall?
  je        .Is_Free_Wall                                       ; yes, the place is not free
  inc       r12d                                                ; go to the next corner
  cmp       r12d, 4                                             ; compare with the count
  jl        .Is_Free_Next                                       ; repeat for all corners
  mov       eax, 1                                              ; all corners are free
  jmp       .Is_Free_Pop_Registers                              ; done
.Is_Free_Wall:
  xor       eax, eax                                            ; the answer is no
.Is_Free_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves along one axis, if there is room.
;
; @details If not, the old place comes back.
;
; @param   rdi  address of the place
; @param   esi  axis, 0 or 1
; @retval  eax  1 if it moved
;
Try_Move:
.Try_Move_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rbx, [rdi+rsi*4]                                    ; address of this part of the place
  mov       r12d, [rbx]                                         ; keep the old number
  movss     xmm0, [Step]                                        ; load the step
  addss     xmm0, [rbx]                                         ; add it
  movss     [rbx], xmm0                                         ; try the new place
  call      Is_Free                                             ; is there room?
  cmp       eax, 0                                              ; is the answer no?
  jne       .Try_Move_Pop_Registers                             ; there is room, stay here
  mov       [rbx], r12d                                         ; go back
.Try_Move_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves the player with the arrow keys.
;
; @details Each axis is tried alone, so one can slide along a wall.
;
; @param   None
; @retval  None
;
Move_Player:
.Move_Player_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, LEFT                                           ; load the first key
  mov       esi, RIGHT                                          ; load the second key
  call      Read_Axis                                           ; which direction?
  mulss     xmm0, [Speed]                                       ; times the speed
  mulss     xmm0, [Time]                                        ; times the time
  movss     [Step], xmm0                                        ; this is the step
  lea       rdi, [Player]                                       ; load address of the place
  mov       esi, 0                                              ; axis 0, to the side
  call      Try_Move                                            ; move, if there is room
  mov       edi, UP                                             ; load the first key
  mov       esi, DOWN                                           ; load the second key
  call      Read_Axis                                           ; which direction?
  mulss     xmm0, [Speed]                                       ; times the speed
  mulss     xmm0, [Time]                                        ; times the time
  movss     [Step], xmm0                                        ; this is the step
  lea       rdi, [Player]                                       ; load address of the place
  mov       esi, 1                                              ; axis 1, up and down
  call      Try_Move                                            ; move, if there is room
.Move_Player_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Reads the time of this picture.
;
; @details After a long break the steps would be too large.
;
; @param   None
; @retval  None
;
Read_Time:
.Read_Time_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  call      GetFrameTime wrt ..plt                              ; seconds since the last picture
  minss     xmm0, [Time_Most]                                   ; never more than this
  movss     [Time], xmm0                                        ; keep it for all steps
.Read_Time_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Looks at the tile below the player.
;
; @details A chip is taken, an open exit ends the game.
;
; @param   None
; @retval  None
;
Take_Things:
.Take_Things_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  cvttss2si edi, [Player]                                       ; load the column
  add       edi, SIZE/2                                         ; go to the center
  cvttss2si esi, [Player+4]                                     ; load the row
  add       esi, SIZE/2                                         ; go to the center
  call      Find_Tile                                           ; which letter is there?
  cmp       byte [rax], 'o'                                     ; is it a chip?
  je        .Take_Things_Chip                                   ; yes, take it
  cmp       byte [rax], 'O'                                     ; is it the open exit?
  jne       .Take_Things_Pop_Registers                          ; no, nothing to do
  mov       dword [State], WON                                  ; the player has won
  jmp       .Take_Things_Pop_Registers                          ; done
.Take_Things_Chip:
  mov       byte [rax], '.'                                     ; the tile is empty now
  add       dword [Score], 10                                   ; ten points
  dec       dword [Chips]                                       ; one chip less
  jnz       .Take_Things_Pop_Registers                          ; there are more
  mov       rax, [Exit]                                         ; load address of the exit
  mov       byte [rax], 'O'                                     ; open it
.Take_Things_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Moves all guards.
;
; @details At a wall a guard turns around.
;
; @param   None
; @retval  None
;
Move_Guards:
.Move_Guards_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rbx, [Guards]                                       ; begin with the first guard
  mov       r12d, [Guard_Count]                                 ; load the count
.Move_Guards_Next:
  cmp       r12d, 0                                             ; is one left?
  je        .Move_Guards_Pop_Registers                          ; no, done
  movss     xmm0, [rbx+Guard.way]                               ; forward or back
  mulss     xmm0, [Guard_Speed]                                 ; times the speed
  mulss     xmm0, [Time]                                        ; times the time
  movss     [Step], xmm0                                        ; this is the step
  mov       rdi, rbx                                            ; load address of the place
  mov       esi, [rbx+Guard.axis]                               ; load the axis
  call      Try_Move                                            ; move, if there is room
  cmp       eax, 0                                              ; was there a wall?
  jne       .Move_Guards_Touch                                  ; no, go on
  xor       dword [rbx+Guard.way], 0x80000000                   ; turn the sign
.Move_Guards_Touch:
  mov       rdi, rbx                                            ; load address of the guard
  call      Check_Touch                                         ; does it catch the player?
  add       rbx, Guard_size                                     ; go to the next guard
  dec       r12d                                                ; one guard less
  jmp       .Move_Guards_Next                                   ; repeat for all
.Move_Guards_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks if a guard has caught the player.
;
; @details The squares are compared, so no root is needed.
;
; @param   rdi  address of the guard
; @retval  None
;
Check_Touch:
.Check_Touch_Measure:
  movss     xmm0, [Player]                                      ; load column of the player
  subss     xmm0, [rdi]                                         ; how far to the side?
  mulss     xmm0, xmm0                                          ; its square
  movss     xmm1, [Player+4]                                    ; load row of the player
  subss     xmm1, [rdi+4]                                       ; how far up or down?
  mulss     xmm1, xmm1                                          ; its square
  addss     xmm0, xmm1                                          ; square of the distance
  ucomiss   xmm0, [Touch]                                       ; is it near enough?
  ja        .Check_Touch_Done                                   ; no, all is well
  mov       rax, [Start]                                        ; load the first place
  mov       [Player], rax                                       ; the player goes back there
  dec       dword [Lives]                                       ; one life less
  jnz       .Check_Touch_Done                                   ; there is one left
  mov       dword [State], LOST                                 ; the game is over
.Check_Touch_Done:
  ret                                                           ; return to caller

;
; @brief   Does one step of the game.
;
; @details Outside of the game only the space bar counts.
;
; @param   None
; @retval  None
;
Play:
.Play_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  cmp       dword [State], PLAY                                 ; is the game running?
  je        .Play_Run                                           ; yes, go there
  mov       edi, SPACE                                          ; load the key
  call      IsKeyPressed wrt ..plt                              ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .Play_Pop_Registers                                 ; yes, wait
  call      Start_Game                                          ; begin
  jmp       .Play_Pop_Registers                                 ; done
.Play_Run:
  call      Read_Time                                           ; how much time has passed?
  call      Move_Player                                         ; move the player
  call      Take_Things                                         ; what is below them?
  call      Move_Guards                                         ; move the guards
.Play_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws all tiles of the map.
;
; @details A tile is one letter.
;
; @param   None
; @retval  None
;
Draw_Map:
.Draw_Map_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  xor       ebx, ebx                                            ; begin with tile 0
.Draw_Map_Next:
  mov       edi, ebx                                            ; load the number of the tile
  call      Draw_Tile                                           ; draw it
  inc       ebx                                                 ; go to the next tile
  cmp       ebx, COLUMNS*ROWS                                   ; compare with the count
  jl        .Draw_Map_Next                                      ; repeat for all
.Draw_Map_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws one tile as a box.
;
; @details A table says how each letter looks.
;
; @param   edi  number of the tile
; @retval  None
;
Draw_Tile:
.Draw_Tile_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       eax, edi                                            ; load the number
  lea       r10, [Map]                                          ; load address of the map
  movzx     r10d, byte [r10+rax]                                ; load the letter
  lea       r11, [Looks]                                        ; begin with the first look
.Draw_Tile_Search:
  cmp       r10d, [r11+Look.letter]                             ; is it this letter?
  je        .Draw_Tile_Found                                    ; yes, draw it
  add       r11, Look_size                                      ; go to the next look
  lea       rcx, [Looks_End]                                    ; load address behind the table
  cmp       r11, rcx                                            ; compare both
  jb        .Draw_Tile_Search                                   ; look again
  jmp       .Draw_Tile_Pop_Registers                            ; this letter is not drawn
.Draw_Tile_Found:
  mov       r10d, [r11+Look.gap]                                ; load the gap
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, COLUMNS                                        ; load the tiles of a row
  div       ecx                                                 ; eax is the row, edx the column
  imul      edx, edx, TILE                                      ; column in pixels
  add       edx, r10d                                           ; and the gap
  imul      eax, eax, TILE                                      ; row in pixels
  lea       eax, [rax+r10+TOP]                                  ; the gap, and the lines above
  mov       edi, edx                                            ; load the left edge
  mov       esi, eax                                            ; load the top edge
  mov       edx, TILE                                           ; load the size of a tile
  sub       edx, r10d                                           ; without the gap on the left
  sub       edx, r10d                                           ; without the gap on the right
  mov       ecx, edx                                            ; the height is the same
  mov       r8d, [r11+Look.color]                               ; load the color
  call      DrawRectangle wrt ..plt                             ; draw the tile
.Draw_Tile_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws the player or a guard.
;
; @details The place is given in pixels of the map.
;
; @param   rdi  address of the place
; @param   esi  color
; @retval  None
;
Draw_Thing:
.Draw_Thing_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       rax, rdi                                            ; keep the address
  mov       r8d, esi                                            ; the color is place 5
  cvttss2si edi, [rax]                                          ; load the column
  cvttss2si esi, [rax+4]                                        ; load the row
  add       esi, TOP                                            ; the map begins lower
  mov       edx, SIZE                                           ; load the width
  mov       ecx, SIZE                                           ; load the height
  call      DrawRectangle wrt ..plt                             ; draw the box
.Draw_Thing_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Writes a number with six digits.
;
; @details The digits are written from the back to the front.
;
; @param   edi  the number
; @param   rsi  address of the room
; @retval  None
;
Write_Score:
.Write_Score_Start:
  mov       eax, edi                                            ; load the number
  mov       r10, rsi                                            ; keep the address
  mov       r11d, 10                                            ; load the divisor
  mov       ecx, 5                                              ; begin with the last place
.Write_Score_Next:
  xor       edx, edx                                            ; clear the upper half
  div       r11d                                                ; take the last digit off
  add       edx, '0'                                            ; make it a letter
  mov       [r10+rcx], dl                                       ; store it
  dec       ecx                                                 ; go one place back
  jns       .Write_Score_Next                                   ; repeat until place 0 is written
  ret                                                           ; return to caller

;
; @brief   Draws one picture of the game.
;
; @details The map first, then the things, then the text.
;
; @param   None
; @retval  None
;
Draw_Game:
.Draw_Game_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  call      Draw_Map                                            ; draw all tiles
  lea       rbx, [Guards]                                       ; begin with the first guard
  mov       r12d, [Guard_Count]                                 ; load the count
.Draw_Game_Guard:
  cmp       r12d, 0                                             ; is one left?
  je        .Draw_Game_Player                                   ; no, go on
  mov       rdi, rbx                                            ; load address of the place
  mov       esi, RED                                            ; load the color
  call      Draw_Thing                                          ; draw the guard
  add       rbx, Guard_size                                     ; go to the next guard
  dec       r12d                                                ; one guard less
  jmp       .Draw_Game_Guard                                    ; repeat for all
.Draw_Game_Player:
  cmp       dword [State], TITLE                                ; is this only the title?
  je        .Draw_Game_Text                                     ; yes, there is no player
  lea       rdi, [Player]                                       ; load address of the place
  mov       esi, GREEN                                          ; load the color
  call      Draw_Thing                                          ; draw the player
.Draw_Game_Text:
  call      Draw_Top                                            ; draw points and lives
  mov       eax, [State]                                        ; load the state
  lea       r10, [Messages]                                     ; load address of the table
  mov       rdi, [r10+rax*8]                                    ; load the text for it
  cmp       rdi, 0                                              ; is there one?
  je        .Draw_Game_Pop_Registers                            ; no, done
  mov       esi, 200                                            ; load the column
  mov       edx, 16                                             ; load the row
  mov       ecx, 20                                             ; load the size of the letters
  mov       r8d, WHITE                                          ; load the color
  call      DrawText wrt ..plt                                  ; draw the message
.Draw_Game_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws the points and the lives.
;
; @details Each life is a small box.
;
; @param   None
; @retval  None
;
Draw_Top:
.Draw_Top_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       edi, [Score]                                        ; load the points
  lea       rsi, [Digits]                                       ; load address of the room
  call      Write_Score                                         ; make a text
  lea       rdi, [Digits]                                       ; load address of the text
  mov       esi, 16                                             ; column
  mov       edx, 16                                             ; row
  mov       ecx, 20                                             ; size of the letters
  mov       r8d, GOLD                                           ; color
  call      DrawText wrt ..plt                                  ; draw the text
  mov       ebx, [Lives]                                        ; load the lives
.Draw_Top_Next:
  dec       ebx                                                 ; one life less
  js        .Draw_Top_Pop_Registers                             ; none is left
  imul      eax, ebx, 24                                        ; 24 pixels for each life
  mov       edi, 600                                            ; the first one is on the right
  sub       edi, eax                                            ; the others are left of it
  mov       esi, 16                                             ; load the top edge
  mov       edx, 16                                             ; load the width
  mov       ecx, 16                                             ; load the height
  mov       r8d, GREEN                                          ; load the color
  call      DrawRectangle wrt ..plt                             ; draw one life
  jmp       .Draw_Top_Next                                      ; repeat for all
.Draw_Top_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Runs the game until somebody closes the window.
;
; @details First one step, then one picture.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, WIDTH                                          ; load the width
  mov       esi, HEIGHT                                         ; load the height
  lea       rdx, [Title]                                        ; load address of the title
  call      InitWindow wrt ..plt                                ; open the window
  mov       edi, 60                                             ; 60 pictures per second
  call      SetTargetFPS wrt ..plt                              ; wait after each picture
.main_Next:
  call      WindowShouldClose wrt ..plt                         ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing wrt ..plt                              ; begin a new picture
  mov       edi, NIGHT                                          ; load the color
  call      ClearBackground wrt ..plt                           ; fill the window
  call      Play                                                ; one step of the game
  call      Draw_Game                                           ; one picture
  call      EndDrawing wrt ..plt                                ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow wrt ..plt                               ; close the window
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
| 14       | `default rel`                                             | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 16       | `extern BeginDrawing`                                     | `BeginDrawing` is not in this file. The linker finds it in a library. |
| 17       | `extern ClearBackground`                                  | `ClearBackground` is not in this file. The linker finds it in a library. |
| 18       | `extern CloseWindow`                                      | `CloseWindow` is not in this file. The linker finds it in a library. |
| 19       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 20       | `extern DrawText`                                         | `DrawText` is not in this file. The linker finds it in a library. |
| 21       | `extern EndDrawing`                                       | `EndDrawing` is not in this file. The linker finds it in a library. |
| 22       | `extern GetFrameTime`                                     | `GetFrameTime` is not in this file. The linker finds it in a library. |
| 23       | `extern InitWindow`                                       | `InitWindow` is not in this file. The linker finds it in a library. |
| 24       | `extern IsKeyDown`                                        | `IsKeyDown` is not in this file. The linker finds it in a library. |
| 25       | `extern IsKeyPressed`                                     | `IsKeyPressed` is not in this file. The linker finds it in a library. |
| 26       | `extern SetTargetFPS`                                     | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 27       | `extern WindowShouldClose`                                | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 29       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 31       | `WIDTH equ 640`                                           | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 32       | `HEIGHT equ 400`                                          | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 33       | `NIGHT equ 0xFF0E0C08`                                    | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 34       | `GREEN equ 0xFF88FF39`                                    | It gives a number a name: `GREEN` means `0xFF88FF39` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 35       | `RED equ 0xFF3C28E6`                                      | It gives a number a name: `RED` means `0xFF3C28E6` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 36       | `GOLD equ 0xFF32BEFA`                                     | It gives a number a name: `GOLD` means `0xFF32BEFA` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 37       | `WHITE equ 0xFFEEF0EB`                                    | It gives a number a name: `WHITE` means `0xFFEEF0EB` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 38       | `GRAY equ 0xFF5A5446`                                     | It gives a number a name: `GRAY` means `0xFF5A5446` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 39       | `DARK equ 0xFF2D2A23`                                     | It gives a number a name: `DARK` means `0xFF2D2A23` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 40       | `LEFT equ 263`                                            | It gives a number a name: `LEFT` means `263` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 41       | `RIGHT equ 262`                                           | It gives a number a name: `RIGHT` means `262` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 42       | `UP equ 265`                                              | It gives a number a name: `UP` means `265` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 43       | `DOWN equ 264`                                            | It gives a number a name: `DOWN` means `264` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 44       | `SPACE equ 32`                                            | It gives a number a name: `SPACE` means `32` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 45       | `TILE equ 32`                                             | It gives a number a name: `TILE` means `32` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 46       | `COLUMNS equ 20`                                          | It gives a number a name: `COLUMNS` means `20` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 47       | `ROWS equ 11`                                             | It gives a number a name: `ROWS` means `11` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 48       | `TOP equ 48`                                              | It gives a number a name: `TOP` means `48` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 49       | `SIZE equ 22`                                             | It gives a number a name: `SIZE` means `22` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 50       | `MARGIN equ 5`                                            | It gives a number a name: `MARGIN` means `5` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 52       | `TITLE equ 0`                                             | It gives a number a name: `TITLE` means `0` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 53       | `PLAY equ 1`                                              | It gives a number a name: `PLAY` means `1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 54       | `WON equ 2`                                               | It gives a number a name: `WON` means `2` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 55       | `LOST equ 3`                                              | It gives a number a name: `LOST` means `3` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 56       | `MOST equ 8`                                              | It gives a number a name: `MOST` means `8` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 58       | `struc Look`                                              | It begins the plan of a thing with several fields, called `Look`. It makes no bytes. NASM only counts the distances of the fields. |
| 59       | `.letter:`                                                | A name for this place inside the data.                       |
| 60       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 61       | `.gap:`                                                   | A name for this place inside the data.                       |
| 62       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 63       | `.color:`                                                 | A name for this place inside the data.                       |
| 64       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 65       | `endstruc`                                                | The plan ends here. NASM now also knows `Look_size`, the number of bytes of one whole thing. |
| 67       | `struc Guard`                                             | It begins the plan of a thing with several fields, called `Guard`. It makes no bytes. NASM only counts the distances of the fields. |
| 68       | `.place:`                                                 | A name for this place inside the data.                       |
| 69       | `resd 2`                                                  | It reserves room in memory: `2` times 4 bytes. It is 0 when the program starts. |
| 70       | `.axis:`                                                  | A name for this place inside the data.                       |
| 71       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 72       | `.way:`                                                   | A name for this place inside the data.                       |
| 73       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 74       | `endstruc`                                                | The plan ends here. NASM now also knows `Guard_size`, the number of bytes of one whole thing. |
| 80       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 81       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 82       | `db "Data Run", 0`                                        | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 83       | `Level:`                                                  | A name for the memory that follows. In the code, `Level` is the address of its first byte, and `[Level]` is what lies there. |
| 84       | `db "####################"`                               | It writes text into memory. `db` means 1 byte for each letter. |
| 85       | `db "#P..#....o...#....o#"`                               | It writes text into memory. `db` means 1 byte for each letter. |
| 86       | `db "#.#.#.####.#.#.##.##"`                               | It writes text into memory. `db` means 1 byte for each letter. |
| 87       | `db "#.#...#o...#...#...#"`                               | It writes text into memory. `db` means 1 byte for each letter. |
| 88       | `db "#.#####.##.#####.#.#"`                               | It writes text into memory. `db` means 1 byte for each letter. |
| 89       | `db "#...h.........h..#o#"`                               | It writes text into memory. `db` means 1 byte for each letter. |
| 90       | `db "#.###.####.###.##..#"`                               | It writes text into memory. `db` means 1 byte for each letter. |
| 91       | `db "#o#...#...v#...#...#"`                               | It writes text into memory. `db` means 1 byte for each letter. |
| 92       | `db "###.#.#.##.#.#.#.#.#"`                               | It writes text into memory. `db` means 1 byte for each letter. |
| 93       | `db "#...#o..#o...#...#E#"`                               | It writes text into memory. `db` means 1 byte for each letter. |
| 94       | `db "####################"`                               | It writes text into memory. `db` means 1 byte for each letter. |
| 95       | `Looks:`                                                  | A name for the memory that follows. In the code, `Looks` is the address of its first byte, and `[Looks]` is what lies there. |
| 96       | `dd '#', 1, GRAY`                                         | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 97       | `dd 'o', 12, GOLD`                                        | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 98       | `dd 'E', 4, DARK`                                         | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 99       | `dd 'O', 4, WHITE`                                        | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 100      | `Looks_End:`                                              | A name for the memory that follows. In the code, `Looks_End` is the address of its first byte, and `[Looks_End]` is what lies there. |
| 101      | `Messages:`                                               | A name for the memory that follows. In the code, `Messages` is the address of its first byte, and `[Messages]` is what lies there. |
| 102      | `dq Text_Title, 0, Text_Won, Text_Lost`                   | It writes 4 numbers into memory. `dq` means 8 bytes for each number. |
| 103      | `Text_Title:`                                             | A name for the memory that follows. In the code, `Text_Title` is the address of its first byte, and `[Text_Title]` is what lies there. |
| 104      | `db "DATA RUN - PRESS SPACE", 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 105      | `Text_Won:`                                               | A name for the memory that follows. In the code, `Text_Won` is the address of its first byte, and `[Text_Won]` is what lies there. |
| 106      | `db "YOU GOT IT ALL", 0`                                  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 107      | `Text_Lost:`                                              | A name for the memory that follows. In the code, `Text_Lost` is the address of its first byte, and `[Text_Lost]` is what lies there. |
| 108      | `db "THEY CAUGHT YOU", 0`                                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 109      | `Speed:`                                                  | A name for the memory that follows. In the code, `Speed` is the address of its first byte, and `[Speed]` is what lies there. |
| 110      | `dd 120.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 111      | `Time_Most:`                                              | A name for the memory that follows. In the code, `Time_Most` is the address of its first byte, and `[Time_Most]` is what lies there. |
| 112      | `dd 0.05`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 113      | `Guard_Speed:`                                            | A name for the memory that follows. In the code, `Guard_Speed` is the address of its first byte, and `[Guard_Speed]` is what lies there. |
| 114      | `dd 90.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 115      | `Touch:`                                                  | A name for the memory that follows. In the code, `Touch` is the address of its first byte, and `[Touch]` is what lies there. |
| 116      | `dd 400.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 117      | `State:`                                                  | A name for the memory that follows. In the code, `State` is the address of its first byte, and `[State]` is what lies there. |
| 118      | `dd TITLE`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 124      | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 125      | `Map:`                                                    | A name for the memory that follows. In the code, `Map` is the address of its first byte, and `[Map]` is what lies there. |
| 126      | `resb COLUMNS*ROWS`                                       | It reserves room in memory: `COLUMNS*ROWS` times 1 byte. It is 0 when the program starts. |
| 127      | `Digits:`                                                 | A name for the memory that follows. In the code, `Digits` is the address of its first byte, and `[Digits]` is what lies there. |
| 128      | `resb 8`                                                  | It reserves room in memory: `8` times 1 byte. It is 0 when the program starts. |
| 129      | `alignb 8`                                                | It leaves bytes empty until the address is divisible by 8.   |
| 130      | `Exit:`                                                   | A name for the memory that follows. In the code, `Exit` is the address of its first byte, and `[Exit]` is what lies there. |
| 131      | `resq 1`                                                  | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 132      | `Player:`                                                 | A name for the memory that follows. In the code, `Player` is the address of its first byte, and `[Player]` is what lies there. |
| 133      | `resd 2`                                                  | It reserves room in memory: `2` times 4 bytes. It is 0 when the program starts. |
| 134      | `Start:`                                                  | A name for the memory that follows. In the code, `Start` is the address of its first byte, and `[Start]` is what lies there. |
| 135      | `resd 2`                                                  | It reserves room in memory: `2` times 4 bytes. It is 0 when the program starts. |
| 136      | `Guards:`                                                 | A name for the memory that follows. In the code, `Guards` is the address of its first byte, and `[Guards]` is what lies there. |
| 137      | `resb MOST*Guard_size`                                    | It reserves room in memory: `MOST*Guard_size` times 1 byte. It is 0 when the program starts. |
| 138      | `Guard_Count:`                                            | A name for the memory that follows. In the code, `Guard_Count` is the address of its first byte, and `[Guard_Count]` is what lies there. |
| 139      | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 140      | `Score:`                                                  | A name for the memory that follows. In the code, `Score` is the address of its first byte, and `[Score]` is what lies there. |
| 141      | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 142      | `Lives:`                                                  | A name for the memory that follows. In the code, `Lives` is the address of its first byte, and `[Lives]` is what lies there. |
| 143      | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 144      | `Chips:`                                                  | A name for the memory that follows. In the code, `Chips` is the address of its first byte, and `[Chips]` is what lies there. |
| 145      | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 146      | `Time:`                                                   | A name for the memory that follows. In the code, `Time` is the address of its first byte, and `[Time]` is what lies there. |
| 147      | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 148      | `Step:`                                                   | A name for the memory that follows. In the code, `Step` is the address of its first byte, and `[Step]` is what lies there. |
| 149      | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 155      | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 165      | `Start_Game:`                                             | The function `Start_Game` begins here. What it does: Begins a new game. |
| 166      | `.Start_Game_Push_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Game_Push_Registers`. |
| 167      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 168      | `mov dword [Score], 0`                                    | It copies the number 0 into the memory at the place that is called `Score` (4 bytes). The old number there is gone. No flag changes. |
| 169      | `mov dword [Lives], 3`                                    | It copies the number 3 into the memory at the place that is called `Lives` (4 bytes). The old number there is gone. No flag changes. |
| 170      | `mov dword [Chips], 0`                                    | It copies the number 0 into the memory at the place that is called `Chips` (4 bytes). The old number there is gone. No flag changes. |
| 171      | `mov dword [Guard_Count], 0`                              | It copies the number 0 into the memory at the place that is called `Guard_Count` (4 bytes). The old number there is gone. No flag changes. |
| 172      | `mov dword [State], PLAY`                                 | It copies the number `PLAY` (that is 1) into the memory at the place that is called `State` (4 bytes). The old number there is gone. No flag changes. |
| 173      | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 174      | `.Start_Game_Next:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Game_Next`. |
| 175      | `lea r10, [Level]`                                        | It works out the address of `Level` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 176      | `mov edi, ebx`                                            | It copies the number in `ebx` into `edi`. `ebx` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 177      | `movzx esi, byte [r10+rbx]`                               | It copies the number in memory at the address in `r10` plus `rbx` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 178      | `call Put_Letter`                                         | It calls the function `Put_Letter`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Put_Letter`. When `Put_Letter` is done, its `ret` comes back to the next line. What `Put_Letter` does: Puts one letter of the level into the map. |
| 179      | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 180      | `cmp ebx, COLUMNS*ROWS`                                   | It compares the number in `ebx` (4 bytes) with the number `COLUMNS*ROWS`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 181      | `jl .Start_Game_Next`                                     | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Start_Game_Next`. If no, it simply goes on with the next line. |
| 182      | `.Start_Game_Pop_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Game_Pop_Registers`. |
| 183      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 184      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 195      | `Put_Letter:`                                             | The function `Put_Letter` begins here. What it does: Puts one letter of the level into the map. |
| 196      | `.Put_Letter_Push_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Push_Registers`. |
| 197      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 198      | `mov r10d, edi`                                           | It copies the number in `edi` into `r10d`. `edi` keeps its number, the old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 199      | `mov r11d, esi`                                           | It copies the number in `esi` into `r11d`. `esi` keeps its number, the old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 200      | `lea rbx, [Map]`                                          | It works out the address of `Map` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 201      | `add rbx, r10`                                            | It adds the number in `r10` to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 202      | `mov byte [rbx], '.'`                                     | It copies the letter . (code 46) into the memory at the address in `rbx` (1 byte). The old number there is gone. No flag changes. |
| 203      | `mov eax, r10d`                                           | It copies the number in `r10d` into `eax`. `r10d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 204      | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 205      | `mov ecx, COLUMNS`                                        | It puts the number `COLUMNS` (that is 20) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 206      | `div ecx`                                                 | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 207      | `imul edx, edx, TILE`                                     | It multiplies the number in `edx` by the number `TILE` (that is 32) and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 208      | `add edx, MARGIN`                                         | It adds the number `MARGIN` (that is 5) to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 209      | `cvtsi2ss xmm0, edx`                                      | It makes a float from the whole number: it takes the number in `edx` and puts the result into `xmm0`. No flag changes. |
| 210      | `imul eax, eax, TILE`                                     | It multiplies the number in `eax` by the number `TILE` (that is 32) and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 211      | `add eax, MARGIN`                                         | It adds the number `MARGIN` (that is 5) to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 212      | `cvtsi2ss xmm1, eax`                                      | It makes a float from the whole number: it takes the number in `eax` and puts the result into `xmm1`. No flag changes. |
| 213      | `cmp r11d, 'P'`                                           | It compares the number in `r11d` (4 bytes) with the letter P (code 80). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 214      | `je .Put_Letter_Player`                                   | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Put_Letter_Player`. If no, it simply goes on with the next line. |
| 215      | `cmp r11d, 'h'`                                           | It compares the number in `r11d` (4 bytes) with the letter h (code 104). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 216      | `je .Put_Letter_Guard`                                    | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Put_Letter_Guard`. If no, it simply goes on with the next line. |
| 217      | `cmp r11d, 'v'`                                           | It compares the number in `r11d` (4 bytes) with the letter v (code 118). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 218      | `je .Put_Letter_Guard`                                    | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Put_Letter_Guard`. If no, it simply goes on with the next line. |
| 219      | `mov [rbx], r11b`                                         | It copies the number in `r11b` into the memory at the address in `rbx` (1 byte). The old number there is gone. No flag changes. |
| 220      | `cmp r11d, 'E'`                                           | It compares the number in `r11d` (4 bytes) with the letter E (code 69). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 221      | `jne .Put_Letter_Chip`                                    | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Put_Letter_Chip`. If no, it simply goes on with the next line. |
| 222      | `mov [Exit], rbx`                                         | It copies the number in `rbx` into the memory at the place that is called `Exit` (8 bytes). The old number there is gone. No flag changes. |
| 223      | `.Put_Letter_Chip:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Chip`. |
| 224      | `cmp r11d, 'o'`                                           | It compares the number in `r11d` (4 bytes) with the letter o (code 111). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 225      | `jne .Put_Letter_Pop_Registers`                           | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Put_Letter_Pop_Registers`. If no, it simply goes on with the next line. |
| 226      | `inc dword [Chips]`                                       | It adds 1 to the memory at the place that is called `Chips` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 227      | `jmp .Put_Letter_Pop_Registers`                           | It jumps to `.Put_Letter_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 228      | `.Put_Letter_Player:`                                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Player`. |
| 229      | `movss [Player], xmm0`                                    | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Player`. No flag changes. |
| 230      | `movss [Player+4], xmm1`                                  | It copies the float (4 bytes) in `xmm1` into the memory at the address of `Player` plus 4. No flag changes. |
| 231      | `mov rax, [Player]`                                       | It goes to the memory at the place that is called `Player`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 232      | `mov [Start], rax`                                        | It copies the number in `rax` into the memory at the place that is called `Start` (8 bytes). The old number there is gone. No flag changes. |
| 233      | `jmp .Put_Letter_Pop_Registers`                           | It jumps to `.Put_Letter_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 234      | `.Put_Letter_Guard:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Guard`. |
| 235      | `mov eax, [Guard_Count]`                                  | It goes to the memory at the place that is called `Guard_Count`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 236      | `inc dword [Guard_Count]`                                 | It adds 1 to the memory at the place that is called `Guard_Count` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 237      | `imul eax, eax, Guard_size`                               | It multiplies the number in `eax` by `Guard_size` (the bytes of one whole `Guard`) and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 238      | `lea rbx, [Guards]`                                       | It works out the address of `Guards` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 239      | `add rbx, rax`                                            | It adds the number in `rax` to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 240      | `movss [rbx+Guard.place], xmm0`                           | It copies the float (4 bytes) in `xmm0` into the memory at the address in `rbx` plus the distance of the field `Guard.place`. No flag changes. |
| 241      | `movss [rbx+Guard.place+4], xmm1`                         | It copies the float (4 bytes) in `xmm1` into the memory at the address in `rbx` plus the distance of the field `Guard.place` plus 4. No flag changes. |
| 242      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 243      | `cmp r11d, 'v'`                                           | It compares the number in `r11d` (4 bytes) with the letter v (code 118). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 244      | `sete al`                                                 | It writes 1 into `al` if both numbers were equal (ZF is 1), and 0 if not. No flag changes. |
| 245      | `mov [rbx+Guard.axis], eax`                               | It copies the number in `eax` into the memory at the address in `rbx` plus the distance of the field `Guard.axis` (4 bytes). The old number there is gone. No flag changes. |
| 246      | `mov dword [rbx+Guard.way], __?float32?__(1.0)`           | It copies the number `__?float32?__(1.0)` into the memory at the address in `rbx` plus the distance of the field `Guard.way` (4 bytes). The old number there is gone. No flag changes. |
| 247      | `.Put_Letter_Pop_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Pop_Registers`. |
| 248      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 249      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 260      | `Read_Axis:`                                              | The function `Read_Axis` begins here. What it does: Turns two keys into a direction. |
| 261      | `.Read_Axis_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Axis_Push_Registers`. |
| 262      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 263      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 264      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 265      | `mov ebx, esi`                                            | It copies the number in `esi` into `ebx`. `esi` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 266      | `call IsKeyDown wrt ..plt`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. The words `wrt ..plt` let the linker find it in a library. |
| 267      | `movzx r12d, al`                                          | It copies the number in `al` (1 byte) into the larger register `r12d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 268      | `mov edi, ebx`                                            | It copies the number in `ebx` into `edi`. `ebx` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 269      | `call IsKeyDown wrt ..plt`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. The words `wrt ..plt` let the linker find it in a library. |
| 270      | `movzx eax, al`                                           | It copies the number in `al` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 271      | `sub eax, r12d`                                           | It subtracts the number in `r12d` from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 272      | `cvtsi2ss xmm0, eax`                                      | It makes a float from the whole number: it takes the number in `eax` and puts the result into `xmm0`. No flag changes. |
| 273      | `.Read_Axis_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Axis_Pop_Registers`. |
| 274      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 275      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 276      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 277      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 288      | `Find_Tile:`                                              | The function `Find_Tile` begins here. What it does: Finds the letter at a place of the map. |
| 289      | `.Find_Tile_Calculate:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Tile_Calculate`. |
| 290      | `shr edi, 5`                                              | It moves all bits of `edi` 5 places to the right. Zeros come in at the left. That is the same as dividing by 32, and the rest is lost. Writing to `edi` sets the upper half of `rdi` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 291      | `shr esi, 5`                                              | It moves all bits of `esi` 5 places to the right. Zeros come in at the left. That is the same as dividing by 32, and the rest is lost. Writing to `esi` sets the upper half of `rsi` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 292      | `imul esi, esi, COLUMNS`                                  | It multiplies the number in `esi` by the number `COLUMNS` (that is 20) and puts the product into `esi`. Writing to `esi` sets the upper half of `rsi` to 0. CF and OF become 1 if the product does not fit. |
| 293      | `add esi, edi`                                            | It adds the number in `edi` to `esi` (4 bytes). The sum stays in `esi`. Writing to `esi` sets the upper half of `rsi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 294      | `lea rax, [Map]`                                          | It works out the address of `Map` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 295      | `add rax, rsi`                                            | It adds the number in `rsi` to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 296      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 306      | `Is_Free:`                                                | The function `Is_Free` begins here. What it does: Asks if a player or a guard can stand at a place. |
| 307      | `.Is_Free_Push_Registers:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Push_Registers`. |
| 308      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 309      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 310      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 311      | `mov rbx, rdi`                                            | It copies the number in `rdi` into `rbx`. `rdi` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 312      | `xor r12d, r12d`                                          | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 313      | `.Is_Free_Next:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Next`. |
| 314      | `cvttss2si edi, [rbx]`                                    | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address in `rbx` and puts the result into `edi`. No flag changes. |
| 315      | `cvttss2si esi, [rbx+4]`                                  | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address in `rbx` plus 4 and puts the result into `esi`. No flag changes. |
| 316      | `test r12d, 1`                                            | It looks at the bits of `r12d` where the number 1 has a 1, and changes nothing but the flags. ZF becomes 1 if all of these bits are 0. |
| 317      | `jz .Is_Free_Row`                                         | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Is_Free_Row`. If no, it simply goes on with the next line. |
| 318      | `add edi, SIZE-1`                                         | It adds the number `SIZE-1` to `edi` (4 bytes). The sum stays in `edi`. Writing to `edi` sets the upper half of `rdi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 319      | `.Is_Free_Row:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Row`. |
| 320      | `test r12d, 2`                                            | It looks at the bits of `r12d` where the number 2 has a 1, and changes nothing but the flags. ZF becomes 1 if all of these bits are 0. |
| 321      | `jz .Is_Free_Look`                                        | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Is_Free_Look`. If no, it simply goes on with the next line. |
| 322      | `add esi, SIZE-1`                                         | It adds the number `SIZE-1` to `esi` (4 bytes). The sum stays in `esi`. Writing to `esi` sets the upper half of `rsi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 323      | `.Is_Free_Look:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Look`. |
| 324      | `call Find_Tile`                                          | It calls the function `Find_Tile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Tile`. When `Find_Tile` is done, its `ret` comes back to the next line. What `Find_Tile` does: Finds the letter at a place of the map. |
| 325      | `cmp byte [rax], '#'`                                     | It compares the number in memory at the address in `rax` (1 byte) with the letter \# (code 35). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 326      | `je .Is_Free_Wall`                                        | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Is_Free_Wall`. If no, it simply goes on with the next line. |
| 327      | `inc r12d`                                                | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 328      | `cmp r12d, 4`                                             | It compares the number in `r12d` (4 bytes) with the number 4. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 329      | `jl .Is_Free_Next`                                        | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Is_Free_Next`. If no, it simply goes on with the next line. |
| 330      | `mov eax, 1`                                              | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 331      | `jmp .Is_Free_Pop_Registers`                              | It jumps to `.Is_Free_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 332      | `.Is_Free_Wall:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Wall`. |
| 333      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 334      | `.Is_Free_Pop_Registers:`                                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Pop_Registers`. |
| 335      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 336      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 337      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 338      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 349      | `Try_Move:`                                               | The function `Try_Move` begins here. What it does: Moves along one axis, if there is room. |
| 350      | `.Try_Move_Push_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Try_Move_Push_Registers`. |
| 351      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 352      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 353      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 354      | `lea rbx, [rdi+rsi*4]`                                    | It works out the address in `rdi` plus `rsi` times 4 and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 355      | `mov r12d, [rbx]`                                         | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 356      | `movss xmm0, [Step]`                                      | It reads a float (4 bytes) from the memory at the place that is called `Step` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 357      | `addss xmm0, [rbx]`                                       | It adds the number in memory at the address in `rbx` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 358      | `movss [rbx], xmm0`                                       | It copies the float (4 bytes) in `xmm0` into the memory at the address in `rbx`. No flag changes. |
| 359      | `call Is_Free`                                            | It calls the function `Is_Free`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Is_Free`. When `Is_Free` is done, its `ret` comes back to the next line. What `Is_Free` does: Asks if a player or a guard can stand at a place. |
| 360      | `cmp eax, 0`                                              | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 361      | `jne .Try_Move_Pop_Registers`                             | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Try_Move_Pop_Registers`. If no, it simply goes on with the next line. |
| 362      | `mov [rbx], r12d`                                         | It copies the number in `r12d` into the memory at the address in `rbx` (4 bytes). The old number there is gone. No flag changes. |
| 363      | `.Try_Move_Pop_Registers:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Try_Move_Pop_Registers`. |
| 364      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 365      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 366      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 367      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 377      | `Move_Player:`                                            | The function `Move_Player` begins here. What it does: Moves the player with the arrow keys. |
| 378      | `.Move_Player_Push_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Player_Push_Registers`. |
| 379      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 380      | `mov edi, LEFT`                                           | It puts the number `LEFT` (that is 263) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 381      | `mov esi, RIGHT`                                          | It puts the number `RIGHT` (that is 262) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 382      | `call Read_Axis`                                          | It calls the function `Read_Axis`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Axis`. When `Read_Axis` is done, its `ret` comes back to the next line. What `Read_Axis` does: Turns two keys into a direction. |
| 383      | `mulss xmm0, [Speed]`                                     | It multiplies `xmm0` by the number in memory at the place that is called `Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 384      | `mulss xmm0, [Time]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Time`. These are floats. The result stays in `xmm0`. No flag changes. |
| 385      | `movss [Step], xmm0`                                      | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Step`. No flag changes. |
| 386      | `lea rdi, [Player]`                                       | It works out the address of `Player` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 387      | `mov esi, 0`                                              | It puts the number 0 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 388      | `call Try_Move`                                           | It calls the function `Try_Move`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Try_Move`. When `Try_Move` is done, its `ret` comes back to the next line. What `Try_Move` does: Moves along one axis, if there is room. |
| 389      | `mov edi, UP`                                             | It puts the number `UP` (that is 265) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 390      | `mov esi, DOWN`                                           | It puts the number `DOWN` (that is 264) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 391      | `call Read_Axis`                                          | It calls the function `Read_Axis`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Axis`. When `Read_Axis` is done, its `ret` comes back to the next line. What `Read_Axis` does: Turns two keys into a direction. |
| 392      | `mulss xmm0, [Speed]`                                     | It multiplies `xmm0` by the number in memory at the place that is called `Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 393      | `mulss xmm0, [Time]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Time`. These are floats. The result stays in `xmm0`. No flag changes. |
| 394      | `movss [Step], xmm0`                                      | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Step`. No flag changes. |
| 395      | `lea rdi, [Player]`                                       | It works out the address of `Player` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 396      | `mov esi, 1`                                              | It puts the number 1 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 397      | `call Try_Move`                                           | It calls the function `Try_Move`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Try_Move`. When `Try_Move` is done, its `ret` comes back to the next line. What `Try_Move` does: Moves along one axis, if there is room. |
| 398      | `.Move_Player_Pop_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Player_Pop_Registers`. |
| 399      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 400      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 410      | `Read_Time:`                                              | The function `Read_Time` begins here. What it does: Reads the time of this picture. |
| 411      | `.Read_Time_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Time_Push_Registers`. |
| 412      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 413      | `call GetFrameTime wrt ..plt`                             | It calls the function `GetFrameTime`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `GetFrameTime`. When `GetFrameTime` is done, its `ret` comes back to the next line. What `GetFrameTime` does: gives the time of one picture. The words `wrt ..plt` let the linker find it in a library. |
| 414      | `minss xmm0, [Time_Most]`                                 | It compares the float in `xmm0` with the number in memory at the place that is called `Time_Most`, and keeps the smaller one in `xmm0`. There is no jump. No flag changes. |
| 415      | `movss [Time], xmm0`                                      | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Time`. No flag changes. |
| 416      | `.Read_Time_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Time_Pop_Registers`. |
| 417      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 418      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 428      | `Take_Things:`                                            | The function `Take_Things` begins here. What it does: Looks at the tile below the player. |
| 429      | `.Take_Things_Push_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Push_Registers`. |
| 430      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 431      | `cvttss2si edi, [Player]`                                 | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the place that is called `Player` and puts the result into `edi`. No flag changes. |
| 432      | `add edi, SIZE/2`                                         | It adds the number `SIZE/2` to `edi` (4 bytes). The sum stays in `edi`. Writing to `edi` sets the upper half of `rdi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 433      | `cvttss2si esi, [Player+4]`                               | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address of `Player` plus 4 and puts the result into `esi`. No flag changes. |
| 434      | `add esi, SIZE/2`                                         | It adds the number `SIZE/2` to `esi` (4 bytes). The sum stays in `esi`. Writing to `esi` sets the upper half of `rsi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 435      | `call Find_Tile`                                          | It calls the function `Find_Tile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Tile`. When `Find_Tile` is done, its `ret` comes back to the next line. What `Find_Tile` does: Finds the letter at a place of the map. |
| 436      | `cmp byte [rax], 'o'`                                     | It compares the number in memory at the address in `rax` (1 byte) with the letter o (code 111). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 437      | `je .Take_Things_Chip`                                    | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Take_Things_Chip`. If no, it simply goes on with the next line. |
| 438      | `cmp byte [rax], 'O'`                                     | It compares the number in memory at the address in `rax` (1 byte) with the letter O (code 79). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 439      | `jne .Take_Things_Pop_Registers`                          | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Take_Things_Pop_Registers`. If no, it simply goes on with the next line. |
| 440      | `mov dword [State], WON`                                  | It copies the number `WON` (that is 2) into the memory at the place that is called `State` (4 bytes). The old number there is gone. No flag changes. |
| 441      | `jmp .Take_Things_Pop_Registers`                          | It jumps to `.Take_Things_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 442      | `.Take_Things_Chip:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Chip`. |
| 443      | `mov byte [rax], '.'`                                     | It copies the letter . (code 46) into the memory at the address in `rax` (1 byte). The old number there is gone. No flag changes. |
| 444      | `add dword [Score], 10`                                   | It adds the number 10 to the memory at the place that is called `Score` (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 445      | `dec dword [Chips]`                                       | It subtracts 1 from the memory at the place that is called `Chips` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 446      | `jnz .Take_Things_Pop_Registers`                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Take_Things_Pop_Registers`. If no, it simply goes on with the next line. |
| 447      | `mov rax, [Exit]`                                         | It goes to the memory at the place that is called `Exit`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 448      | `mov byte [rax], 'O'`                                     | It copies the letter O (code 79) into the memory at the address in `rax` (1 byte). The old number there is gone. No flag changes. |
| 449      | `.Take_Things_Pop_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Pop_Registers`. |
| 450      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 451      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 461      | `Move_Guards:`                                            | The function `Move_Guards` begins here. What it does: Moves all guards. |
| 462      | `.Move_Guards_Push_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Guards_Push_Registers`. |
| 463      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 464      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 465      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 466      | `lea rbx, [Guards]`                                       | It works out the address of `Guards` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 467      | `mov r12d, [Guard_Count]`                                 | It goes to the memory at the place that is called `Guard_Count`, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 468      | `.Move_Guards_Next:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Guards_Next`. |
| 469      | `cmp r12d, 0`                                             | It compares the number in `r12d` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 470      | `je .Move_Guards_Pop_Registers`                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Move_Guards_Pop_Registers`. If no, it simply goes on with the next line. |
| 471      | `movss xmm0, [rbx+Guard.way]`                             | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Guard.way` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 472      | `mulss xmm0, [Guard_Speed]`                               | It multiplies `xmm0` by the number in memory at the place that is called `Guard_Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 473      | `mulss xmm0, [Time]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Time`. These are floats. The result stays in `xmm0`. No flag changes. |
| 474      | `movss [Step], xmm0`                                      | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Step`. No flag changes. |
| 475      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 476      | `mov esi, [rbx+Guard.axis]`                               | It goes to the memory at the address in `rbx` plus the distance of the field `Guard.axis`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 477      | `call Try_Move`                                           | It calls the function `Try_Move`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Try_Move`. When `Try_Move` is done, its `ret` comes back to the next line. What `Try_Move` does: Moves along one axis, if there is room. |
| 478      | `cmp eax, 0`                                              | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 479      | `jne .Move_Guards_Touch`                                  | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Move_Guards_Touch`. If no, it simply goes on with the next line. |
| 480      | `xor dword [rbx+Guard.way], 0x80000000`                   | It turns every bit of the memory at the address in `rbx` plus the distance of the field `Guard.way` around where the number `0x80000000` (2147483648) has a 1, and leaves the others alone. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 481      | `.Move_Guards_Touch:`                                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Guards_Touch`. |
| 482      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 483      | `call Check_Touch`                                        | It calls the function `Check_Touch`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Check_Touch`. When `Check_Touch` is done, its `ret` comes back to the next line. What `Check_Touch` does: Asks if a guard has caught the player. |
| 484      | `add rbx, Guard_size`                                     | It adds the number `Guard_size` (the bytes of one whole `Guard`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 485      | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 486      | `jmp .Move_Guards_Next`                                   | It jumps to `.Move_Guards_Next`, always, without a question. The program goes on there. No flag changes. |
| 487      | `.Move_Guards_Pop_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Guards_Pop_Registers`. |
| 488      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 489      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 490      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 491      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 501      | `Check_Touch:`                                            | The function `Check_Touch` begins here. What it does: Asks if a guard has caught the player. |
| 502      | `.Check_Touch_Measure:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Check_Touch_Measure`. |
| 503      | `movss xmm0, [Player]`                                    | It reads a float (4 bytes) from the memory at the place that is called `Player` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 504      | `subss xmm0, [rdi]`                                       | It subtracts the number in memory at the address in `rdi` from `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 505      | `mulss xmm0, xmm0`                                        | It multiplies `xmm0` by the number in `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 506      | `movss xmm1, [Player+4]`                                  | It reads a float (4 bytes) from the memory at the address of `Player` plus 4 into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 507      | `subss xmm1, [rdi+4]`                                     | It subtracts the number in memory at the address in `rdi` plus 4 from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 508      | `mulss xmm1, xmm1`                                        | It multiplies `xmm1` by the number in `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 509      | `addss xmm0, xmm1`                                        | It adds the number in `xmm1` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 510      | `ucomiss xmm0, [Touch]`                                   | It compares the float in `xmm0` with the number in memory at the place that is called `Touch`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 511      | `ja .Check_Touch_Done`                                    | It asks: was the first number above the second, without a sign? The flags know it: yes means CF is 0 and ZF is 0. If yes, the program goes on at `.Check_Touch_Done`. If no, it simply goes on with the next line. |
| 512      | `mov rax, [Start]`                                        | It goes to the memory at the place that is called `Start`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 513      | `mov [Player], rax`                                       | It copies the number in `rax` into the memory at the place that is called `Player` (8 bytes). The old number there is gone. No flag changes. |
| 514      | `dec dword [Lives]`                                       | It subtracts 1 from the memory at the place that is called `Lives` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 515      | `jnz .Check_Touch_Done`                                   | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Check_Touch_Done`. If no, it simply goes on with the next line. |
| 516      | `mov dword [State], LOST`                                 | It copies the number `LOST` (that is 3) into the memory at the place that is called `State` (4 bytes). The old number there is gone. No flag changes. |
| 517      | `.Check_Touch_Done:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Check_Touch_Done`. |
| 518      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 528      | `Play:`                                                   | The function `Play` begins here. What it does: Does one step of the game. |
| 529      | `.Play_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Play_Push_Registers`. |
| 530      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 531      | `cmp dword [State], PLAY`                                 | It compares the number in memory at the place that is called `State` (4 bytes) with the number `PLAY` (that is 1). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 532      | `je .Play_Run`                                            | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Play_Run`. If no, it simply goes on with the next line. |
| 533      | `mov edi, SPACE`                                          | It puts the number `SPACE` (that is 32) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 534      | `call IsKeyPressed wrt ..plt`                             | It calls the function `IsKeyPressed`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyPressed`. When `IsKeyPressed` is done, its `ret` comes back to the next line. What `IsKeyPressed` does: asks if a key was just pressed. The words `wrt ..plt` let the linker find it in a library. |
| 535      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 536      | `jz .Play_Pop_Registers`                                  | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Play_Pop_Registers`. If no, it simply goes on with the next line. |
| 537      | `call Start_Game`                                         | It calls the function `Start_Game`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Game`. When `Start_Game` is done, its `ret` comes back to the next line. What `Start_Game` does: Begins a new game. |
| 538      | `jmp .Play_Pop_Registers`                                 | It jumps to `.Play_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 539      | `.Play_Run:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Play_Run`. |
| 540      | `call Read_Time`                                          | It calls the function `Read_Time`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Time`. When `Read_Time` is done, its `ret` comes back to the next line. What `Read_Time` does: Reads the time of this picture. |
| 541      | `call Move_Player`                                        | It calls the function `Move_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Player`. When `Move_Player` is done, its `ret` comes back to the next line. What `Move_Player` does: Moves the player with the arrow keys. |
| 542      | `call Take_Things`                                        | It calls the function `Take_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Things`. When `Take_Things` is done, its `ret` comes back to the next line. What `Take_Things` does: Looks at the tile below the player. |
| 543      | `call Move_Guards`                                        | It calls the function `Move_Guards`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Guards`. When `Move_Guards` is done, its `ret` comes back to the next line. What `Move_Guards` does: Moves all guards. |
| 544      | `.Play_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Play_Pop_Registers`. |
| 545      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 546      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 556      | `Draw_Map:`                                               | The function `Draw_Map` begins here. What it does: Draws all tiles of the map. |
| 557      | `.Draw_Map_Push_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Map_Push_Registers`. |
| 558      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 559      | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 560      | `.Draw_Map_Next:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Map_Next`. |
| 561      | `mov edi, ebx`                                            | It copies the number in `ebx` into `edi`. `ebx` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 562      | `call Draw_Tile`                                          | It calls the function `Draw_Tile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Tile`. When `Draw_Tile` is done, its `ret` comes back to the next line. What `Draw_Tile` does: Draws one tile as a box. |
| 563      | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 564      | `cmp ebx, COLUMNS*ROWS`                                   | It compares the number in `ebx` (4 bytes) with the number `COLUMNS*ROWS`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 565      | `jl .Draw_Map_Next`                                       | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Draw_Map_Next`. If no, it simply goes on with the next line. |
| 566      | `.Draw_Map_Pop_Registers:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Map_Pop_Registers`. |
| 567      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 568      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 578      | `Draw_Tile:`                                              | The function `Draw_Tile` begins here. What it does: Draws one tile as a box. |
| 579      | `.Draw_Tile_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Tile_Push_Registers`. |
| 580      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 581      | `mov eax, edi`                                            | It copies the number in `edi` into `eax`. `edi` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 582      | `lea r10, [Map]`                                          | It works out the address of `Map` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 583      | `movzx r10d, byte [r10+rax]`                              | It copies the number in memory at the address in `r10` plus `rax` (1 byte) into the larger register `r10d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 584      | `lea r11, [Looks]`                                        | It works out the address of `Looks` and puts this address into `r11`. It only calculates: it does not read the memory. No flag changes. |
| 585      | `.Draw_Tile_Search:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Tile_Search`. |
| 586      | `cmp r10d, [r11+Look.letter]`                             | It compares the number in `r10d` (4 bytes) with the number in memory at the address in `r11` plus the distance of the field `Look.letter`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 587      | `je .Draw_Tile_Found`                                     | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Draw_Tile_Found`. If no, it simply goes on with the next line. |
| 588      | `add r11, Look_size`                                      | It adds the number `Look_size` (the bytes of one whole `Look`) to `r11` (8 bytes). The sum stays in `r11`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 589      | `lea rcx, [Looks_End]`                                    | It works out the address of `Looks_End` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 590      | `cmp r11, rcx`                                            | It compares the number in `r11` (8 bytes) with the number in `rcx`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 591      | `jb .Draw_Tile_Search`                                    | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Draw_Tile_Search`. If no, it simply goes on with the next line. |
| 592      | `jmp .Draw_Tile_Pop_Registers`                            | It jumps to `.Draw_Tile_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 593      | `.Draw_Tile_Found:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Tile_Found`. |
| 594      | `mov r10d, [r11+Look.gap]`                                | It goes to the memory at the address in `r11` plus the distance of the field `Look.gap`, reads 4 bytes and copies them into `r10d`. The memory keeps its number. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 595      | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 596      | `mov ecx, COLUMNS`                                        | It puts the number `COLUMNS` (that is 20) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 597      | `div ecx`                                                 | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 598      | `imul edx, edx, TILE`                                     | It multiplies the number in `edx` by the number `TILE` (that is 32) and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 599      | `add edx, r10d`                                           | It adds the number in `r10d` to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 600      | `imul eax, eax, TILE`                                     | It multiplies the number in `eax` by the number `TILE` (that is 32) and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 601      | `lea eax, [rax+r10+TOP]`                                  | It works out the address in `rax` plus `r10` plus `TOP` (that is 48) and puts this address into `eax`. It only calculates: it does not read the memory. No flag changes. |
| 602      | `mov edi, edx`                                            | It copies the number in `edx` into `edi`. `edx` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 603      | `mov esi, eax`                                            | It copies the number in `eax` into `esi`. `eax` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 604      | `mov edx, TILE`                                           | It puts the number `TILE` (that is 32) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 605      | `sub edx, r10d`                                           | It subtracts the number in `r10d` from `edx` (4 bytes). The difference stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 606      | `sub edx, r10d`                                           | It subtracts the number in `r10d` from `edx` (4 bytes). The difference stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 607      | `mov ecx, edx`                                            | It copies the number in `edx` into `ecx`. `edx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 608      | `mov r8d, [r11+Look.color]`                               | It goes to the memory at the address in `r11` plus the distance of the field `Look.color`, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 609      | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 610      | `.Draw_Tile_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Tile_Pop_Registers`. |
| 611      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 612      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 623      | `Draw_Thing:`                                             | The function `Draw_Thing` begins here. What it does: Draws the player or a guard. |
| 624      | `.Draw_Thing_Push_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Thing_Push_Registers`. |
| 625      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 626      | `mov rax, rdi`                                            | It copies the number in `rdi` into `rax`. `rdi` keeps its number, the old number in `rax` is gone. No flag changes. |
| 627      | `mov r8d, esi`                                            | It copies the number in `esi` into `r8d`. `esi` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 628      | `cvttss2si edi, [rax]`                                    | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address in `rax` and puts the result into `edi`. No flag changes. |
| 629      | `cvttss2si esi, [rax+4]`                                  | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address in `rax` plus 4 and puts the result into `esi`. No flag changes. |
| 630      | `add esi, TOP`                                            | It adds the number `TOP` (that is 48) to `esi` (4 bytes). The sum stays in `esi`. Writing to `esi` sets the upper half of `rsi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 631      | `mov edx, SIZE`                                           | It puts the number `SIZE` (that is 22) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 632      | `mov ecx, SIZE`                                           | It puts the number `SIZE` (that is 22) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 633      | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 634      | `.Draw_Thing_Pop_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Thing_Pop_Registers`. |
| 635      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 636      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 647      | `Write_Score:`                                            | The function `Write_Score` begins here. What it does: Writes a number with six digits. |
| 648      | `.Write_Score_Start:`                                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Write_Score_Start`. |
| 649      | `mov eax, edi`                                            | It copies the number in `edi` into `eax`. `edi` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 650      | `mov r10, rsi`                                            | It copies the number in `rsi` into `r10`. `rsi` keeps its number, the old number in `r10` is gone. No flag changes. |
| 651      | `mov r11d, 10`                                            | It puts the number 10 into `r11d`. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 652      | `mov ecx, 5`                                              | It puts the number 5 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 653      | `.Write_Score_Next:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Write_Score_Next`. |
| 654      | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 655      | `div r11d`                                                | It divides the number in `edx` and `eax` together by the number in `r11d`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 656      | `add edx, '0'`                                            | It adds the letter 0 (code 48) to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 657      | `mov [r10+rcx], dl`                                       | It copies the number in `dl` into the memory at the address in `r10` plus `rcx` (1 byte). The old number there is gone. No flag changes. |
| 658      | `dec ecx`                                                 | It subtracts 1 from `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 659      | `jns .Write_Score_Next`                                   | It asks: was the result 0 or more? The flags know it: yes means SF is 0. If yes, the program goes on at `.Write_Score_Next`. If no, it simply goes on with the next line. |
| 660      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 670      | `Draw_Game:`                                              | The function `Draw_Game` begins here. What it does: Draws one picture of the game. |
| 671      | `.Draw_Game_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Push_Registers`. |
| 672      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 673      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 674      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 675      | `call Draw_Map`                                           | It calls the function `Draw_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Map`. When `Draw_Map` is done, its `ret` comes back to the next line. What `Draw_Map` does: Draws all tiles of the map. |
| 676      | `lea rbx, [Guards]`                                       | It works out the address of `Guards` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 677      | `mov r12d, [Guard_Count]`                                 | It goes to the memory at the place that is called `Guard_Count`, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 678      | `.Draw_Game_Guard:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Guard`. |
| 679      | `cmp r12d, 0`                                             | It compares the number in `r12d` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 680      | `je .Draw_Game_Player`                                    | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Draw_Game_Player`. If no, it simply goes on with the next line. |
| 681      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 682      | `mov esi, RED`                                            | It puts the number `RED` (that is 0xFF3C28E6) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 683      | `call Draw_Thing`                                         | It calls the function `Draw_Thing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Thing`. When `Draw_Thing` is done, its `ret` comes back to the next line. What `Draw_Thing` does: Draws the player or a guard. |
| 684      | `add rbx, Guard_size`                                     | It adds the number `Guard_size` (the bytes of one whole `Guard`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 685      | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 686      | `jmp .Draw_Game_Guard`                                    | It jumps to `.Draw_Game_Guard`, always, without a question. The program goes on there. No flag changes. |
| 687      | `.Draw_Game_Player:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Player`. |
| 688      | `cmp dword [State], TITLE`                                | It compares the number in memory at the place that is called `State` (4 bytes) with the number `TITLE` (that is 0). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 689      | `je .Draw_Game_Text`                                      | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Draw_Game_Text`. If no, it simply goes on with the next line. |
| 690      | `lea rdi, [Player]`                                       | It works out the address of `Player` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 691      | `mov esi, GREEN`                                          | It puts the number `GREEN` (that is 0xFF88FF39) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 692      | `call Draw_Thing`                                         | It calls the function `Draw_Thing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Thing`. When `Draw_Thing` is done, its `ret` comes back to the next line. What `Draw_Thing` does: Draws the player or a guard. |
| 693      | `.Draw_Game_Text:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Text`. |
| 694      | `call Draw_Top`                                           | It calls the function `Draw_Top`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Top`. When `Draw_Top` is done, its `ret` comes back to the next line. What `Draw_Top` does: Draws the points and the lives. |
| 695      | `mov eax, [State]`                                        | It goes to the memory at the place that is called `State`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 696      | `lea r10, [Messages]`                                     | It works out the address of `Messages` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 697      | `mov rdi, [r10+rax*8]`                                    | It goes to the memory at the address in `r10` plus `rax` times 8, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 698      | `cmp rdi, 0`                                              | It compares the number in `rdi` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 699      | `je .Draw_Game_Pop_Registers`                             | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Draw_Game_Pop_Registers`. If no, it simply goes on with the next line. |
| 700      | `mov esi, 200`                                            | It puts the number 200 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 701      | `mov edx, 16`                                             | It puts the number 16 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 702      | `mov ecx, 20`                                             | It puts the number 20 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 703      | `mov r8d, WHITE`                                          | It puts the number `WHITE` (that is 0xFFEEF0EB) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 704      | `call DrawText wrt ..plt`                                 | It calls the function `DrawText`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawText`. When `DrawText` is done, its `ret` comes back to the next line. What `DrawText` does: draws text. The words `wrt ..plt` let the linker find it in a library. |
| 705      | `.Draw_Game_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Pop_Registers`. |
| 706      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 707      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 708      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 709      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 719      | `Draw_Top:`                                               | The function `Draw_Top` begins here. What it does: Draws the points and the lives. |
| 720      | `.Draw_Top_Push_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Top_Push_Registers`. |
| 721      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 722      | `mov edi, [Score]`                                        | It goes to the memory at the place that is called `Score`, reads 4 bytes and copies them into `edi`. The memory keeps its number. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 723      | `lea rsi, [Digits]`                                       | It works out the address of `Digits` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 724      | `call Write_Score`                                        | It calls the function `Write_Score`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Write_Score`. When `Write_Score` is done, its `ret` comes back to the next line. What `Write_Score` does: Writes a number with six digits. |
| 725      | `lea rdi, [Digits]`                                       | It works out the address of `Digits` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 726      | `mov esi, 16`                                             | It puts the number 16 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 727      | `mov edx, 16`                                             | It puts the number 16 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 728      | `mov ecx, 20`                                             | It puts the number 20 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 729      | `mov r8d, GOLD`                                           | It puts the number `GOLD` (that is 0xFF32BEFA) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 730      | `call DrawText wrt ..plt`                                 | It calls the function `DrawText`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawText`. When `DrawText` is done, its `ret` comes back to the next line. What `DrawText` does: draws text. The words `wrt ..plt` let the linker find it in a library. |
| 731      | `mov ebx, [Lives]`                                        | It goes to the memory at the place that is called `Lives`, reads 4 bytes and copies them into `ebx`. The memory keeps its number. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 732      | `.Draw_Top_Next:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Top_Next`. |
| 733      | `dec ebx`                                                 | It subtracts 1 from `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 734      | `js .Draw_Top_Pop_Registers`                              | It asks: was the result below 0? The flags know it: yes means SF is 1. If yes, the program goes on at `.Draw_Top_Pop_Registers`. If no, it simply goes on with the next line. |
| 735      | `imul eax, ebx, 24`                                       | It multiplies the number in `ebx` by 24 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 736      | `mov edi, 600`                                            | It puts the number 600 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 737      | `sub edi, eax`                                            | It subtracts the number in `eax` from `edi` (4 bytes). The difference stays in `edi`. Writing to `edi` sets the upper half of `rdi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 738      | `mov esi, 16`                                             | It puts the number 16 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 739      | `mov edx, 16`                                             | It puts the number 16 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 740      | `mov ecx, 16`                                             | It puts the number 16 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 741      | `mov r8d, GREEN`                                          | It puts the number `GREEN` (that is 0xFF88FF39) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 742      | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 743      | `jmp .Draw_Top_Next`                                      | It jumps to `.Draw_Top_Next`, always, without a question. The program goes on there. No flag changes. |
| 744      | `.Draw_Top_Pop_Registers:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Top_Pop_Registers`. |
| 745      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 746      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 756      | `main:`                                                   | The function `main` begins here. What it does: Runs the game until somebody closes the window. |
| 757      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 758      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 759      | `mov edi, WIDTH`                                          | It puts the number `WIDTH` (that is 640) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 760      | `mov esi, HEIGHT`                                         | It puts the number `HEIGHT` (that is 400) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 761      | `lea rdx, [Title]`                                        | It works out the address of `Title` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 762      | `call InitWindow wrt ..plt`                               | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. The words `wrt ..plt` let the linker find it in a library. |
| 763      | `mov edi, 60`                                             | It puts the number 60 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 764      | `call SetTargetFPS wrt ..plt`                             | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. The words `wrt ..plt` let the linker find it in a library. |
| 765      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 766      | `call WindowShouldClose wrt ..plt`                        | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. The words `wrt ..plt` let the linker find it in a library. |
| 767      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 768      | `jnz .main_Close`                                         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 769      | `call BeginDrawing wrt ..plt`                             | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. The words `wrt ..plt` let the linker find it in a library. |
| 770      | `mov edi, NIGHT`                                          | It puts the number `NIGHT` (that is 0xFF0E0C08) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 771      | `call ClearBackground wrt ..plt`                          | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. The words `wrt ..plt` let the linker find it in a library. |
| 772      | `call Play`                                               | It calls the function `Play`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Play`. When `Play` is done, its `ret` comes back to the next line. What `Play` does: Does one step of the game. |
| 773      | `call Draw_Game`                                          | It calls the function `Draw_Game`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Game`. When `Draw_Game` is done, its `ret` comes back to the next line. What `Draw_Game` does: Draws one picture of the game. |
| 774      | `call EndDrawing wrt ..plt`                               | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. The words `wrt ..plt` let the linker find it in a library. |
| 775      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 776      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 777      | `call CloseWindow wrt ..plt`                              | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. The words `wrt ..plt` let the linker find it in a library. |
| 778      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 779      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 780      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 781      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 787      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `game` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK070
$ nasm -f elf64 game.asm
$ gcc game.o -o game -L../lib -lraylib -lGL -lX11 -lm
$ gdb -q ./game
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555e9d3 in main ()
(gdb) x/i $rip
=> 0x55555555e9d3 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 70 game
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 616, line 758: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e9d3 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe268     140737488347752        r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x7fffffffe258     140737488347736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe120     0x7fffffffe120       * rip    0x55555555e9d7     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
0x7fffffffe150:    0x00007fffffffe180    0x00007ffff7ab3eff
```

- **What:** `rsp` held `0x7fffffffe128`. The processor calculates 0x7fffffffe128 − 8 = 0x7fffffffe120 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe128` and is now `0x7fffffffe120`. `rip` was `0x55555555e9d3` and is now `0x55555555e9d7`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 616, line 759: `mov edi, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e9d7 <main+4>:    mov    edi,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe268     140737488347752        r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x7fffffffe258     140737488347736        r13 0x1                1                      fs     0x0                0
* rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe120     0x7fffffffe120       * rip    0x55555555e9dc     <main+9>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
0x7fffffffe150:    0x00007fffffffe180    0x00007ffff7ab3eff
```

- **What:** It puts the number 640 (in hex `0x280`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x280`. `rip` was `0x55555555e9d7` and is now `0x55555555e9dc`. The instruction is 5 bytes long (`bf 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 616, line 760: `mov esi, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e9dc <main+9>:    mov    esi,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe268     140737488347752        r12 0x7fffffffe258     140737488347736        es     0x0                0
* rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe120     0x7fffffffe120       * rip    0x55555555e9e1     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
0x7fffffffe150:    0x00007fffffffe180    0x00007ffff7ab3eff
```

- **What:** It puts the number 400 (in hex `0x190`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe258` (with a sign that is -7592). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe258` and is now `0x190`. `rip` was `0x55555555e9dc` and is now `0x55555555e9e1`. The instruction is 5 bytes long (`be 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 616, line 761: `lea rdx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x55555555e9e1 <main+14>:    lea    rdx,[rip+0xe7628]        # 0x555555646010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
* rdx 0x555555646010     93824993222672         r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe120     0x7fffffffe120       * rip    0x55555555e9e8     <main+21>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
0x7fffffffe150:    0x00007fffffffe180    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646010` goes into `rdx`. This is the address of `Title`.
- **Registers:**  `rdx` was `0x7fffffffe268` and is now `0x555555646010`. `rip` was `0x55555555e9e1` and is now `0x55555555e9e8`. The instruction is 7 bytes long (`48 8d 15 28 76 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 616, line 762: `call InitWindow wrt ..plt`

*open the window*

```text
(gdb) x/i $rip
=> 0x55555555e9e8 <main+21>:    call   0x55555555ea30 <InitWindow>
(gdb) nexti
[New LWP 96557]
[New LWP 96558]
[New LWP 96559]
[New LWP 96560]
[New LWP 96561]
[New LWP 96562]
[New LWP 96563]
[New LWP 96564]
[New LWP 96565]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe258     140737488347736        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x78dde6e5fd29f055 8709371129873690709    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe120     0x7fffffffe120       * rip    0x55555555e9ed     <main+26>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
0x7fffffffe150:    0x00007fffffffe180    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100}, v8_half = {0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100}, v4_float = {0x41000000, 0x41000000, 0x41000000, 0x41000000}, v2_double = {0x4100000041000000, 0x4100000041000000}, v16_int8 = {0x0, 0x0, 0x0, 0x41, 0x0, 0x0, 0x0, 0x41, 0x0, 0x0, 0x0, 0x41, 0x0, 0x0, 0x0, 0x41}, v8_int16 = {0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100}, v4_int32 = {0x41000000, 0x41000000, 0x41000000, 0x41000000}, v2_int64 = {0x4100000041000000, 0x4100000041000000}, uint128 = 0x41000000410000004100000041000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2, 0x0, 0x0, 0x0}, v2_double = {0x2, 0x0}, v16_int8 = {0x2, 0x0 <repeats 15 times>}, v8_int16 = {0x2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2, 0x0, 0x0, 0x0}, v2_int64 = {0x2, 0x0}, uint128 = 0x2}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v8_half = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v4_float = {0xff00ff, 0xff00ff, 0xff00ff, 0xff00ff}, v2_double = {0xff00ff00ff00ff, 0xff00ff00ff00ff}, v16_int8 = {0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0}, v8_int16 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v4_int32 = {0xff00ff, 0xff00ff, 0xff00ff, 0xff00ff}, v2_int64 = {0xff00ff00ff00ff, 0xff00ff00ff00ff}, uint128 = 0xff00ff00ff00ff00ff00ff00ff00ff}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v8_half = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v4_float = {0xff00ff, 0xff00ff, 0xff00ff, 0xff00ff}, v2_double = {0xff00ff00ff00ff, 0xff00ff00ff00ff}, v16_int8 = {0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0}, v8_int16 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v4_int32 = {0xff00ff, 0xff00ff, 0xff00ff, 0xff00ff}, v2_int64 = {0xff00ff00ff00ff, 0xff00ff00ff00ff}, uint128 = 0xff00ff00ff00ff00ff00ff00ff00ff}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3b4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3b4ccccd, 0x0}, uint128 = 0x3b4ccccd}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v8_half = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_float = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_double = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_int32 = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_int64 = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, uint128 = 0x3f7f00003f7f00003f7f00003f7f0000}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x360, 0xf465, 0x7fff, 0x0, 0x180, 0xf465, 0x7fff, 0x0}, v8_half = {0x360, 0xf465, 0x7fff, 0x0, 0x180, 0xf465, 0x7fff, 0x0}, v4_float = {0xf4650360, 0x7fff, 0xf4650180, 0x7fff}, v2_double = {0x7ffff4650360, 0x7ffff4650180}, v16_int8 = {0x60, 0x3, 0x65, 0xf4, 0xff, 0x7f, 0x0, 0x0, 0x80, 0x1, 0x65, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x360, 0xf465, 0x7fff, 0x0, 0x180, 0xf465, 0x7fff, 0x0}, v4_int32 = {0xf4650360, 0x7fff, 0xf4650180, 0x7fff}, v2_int64 = {0x7ffff4650360, 0x7ffff4650180}, uint128 = 0x7ffff465018000007ffff4650360}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0xda00, 0xf464, 0x7fff, 0x0, 0xea20, 0xf464, 0x7fff, 0x0}, v8_half = {0xda00, 0xf464, 0x7fff, 0x0, 0xea20, 0xf464, 0x7fff, 0x0}, v4_float = {0xf464da00, 0x7fff, 0xf464ea20, 0x7fff}, v2_double = {0x7ffff464da00, 0x7ffff464ea20}, v16_int8 = {0x0, 0xda, 0x64, 0xf4, 0xff, 0x7f, 0x0, 0x0, 0x20, 0xea, 0x64, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xda00, 0xf464, 0x7fff, 0x0, 0xea20, 0xf464, 0x7fff, 0x0}, v4_int32 = {0xf464da00, 0x7fff, 0xf464ea20, 0x7fff}, v2_int64 = {0x7ffff464da00, 0x7ffff464ea20}, uint128 = 0x7ffff464ea2000007ffff464da00}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x201, 0x3, 0x605, 0x407, 0xa09, 0x80b, 0xe0d, 0xc0f}, v8_half = {0x201, 0x3, 0x605, 0x407, 0xa09, 0x80b, 0xe0d, 0xc0f}, v4_float = {0x30201, 0x4070605, 0x80b0a09, 0xc0f0e0d}, v2_double = {0x407060500030201, 0xc0f0e0d080b0a09}, v16_int8 = {0x1, 0x2, 0x3, 0x0, 0x5, 0x6, 0x7, 0x4, 0x9, 0xa, 0xb, 0x8, 0xd, 0xe, 0xf, 0xc}, v8_int16 = {0x201, 0x3, 0x605, 0x407, 0xa09, 0x80b, 0xe0d, 0xc0f}, v4_int32 = {0x30201, 0x4070605, 0x80b0a09, 0xc0f0e0d}, v2_int64 = {0x407060500030201, 0xc0f0e0d080b0a09}, uint128 = 0xc0f0e0d080b0a090407060500030201}
```

- **What:** It calls a function that we did not write: `InitWindow wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x555555645098` and is now `0xe3830d20`. `rdx` was `0x555555646010` and is now `0x71c18690`. `rsi` was `0x190` and is now `0xbeeb8da01859f727`. `rdi` was `0x280` and is now `0x78dde6e5fd29f055`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x55555555e9e8` and is now `0x55555555e9ed`. The instruction is 5 bytes long (`e8 43 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 616, line 763: `mov edi, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x55555555e9ed <main+26>:    mov    edi,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe120     0x7fffffffe120       * rip    0x55555555e9f2     <main+31>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
0x7fffffffe150:    0x00007fffffffe180    0x00007ffff7ab3eff
```

- **What:** It puts the number 60 (in hex `0x3c`) into `edi`. That fills 4 bytes. Before, `edi` held `0xfd29f055`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x55555555e9ed` and is now `0x55555555e9f2`. The instruction is 5 bytes long (`bf 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 616, line 764: `call SetTargetFPS wrt ..plt`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x55555555e9f2 <main+31>:    call   0x55555555eb5a <SetTargetFPS>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555e9f7
(gdb) continue
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe120     0x7fffffffe120       * rip    0x55555555e9f7     <main.main_Next>    gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
0x7fffffffe150:    0x00007fffffffe180    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `SetTargetFPS wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x55555555e9f2` and is now `0x55555555e9f7`. The instruction is 5 bytes long (`e8 63 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 616, line 766: `call WindowShouldClose wrt ..plt`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x55555555e9f7 <main.main_Next>:    call   0x55555555ea97 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe120     0x7fffffffe120       * rip    0x55555555e9fc     <main.main_Next+5>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x297              [ CF PF AF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
0x7fffffffe150:    0x00007fffffffe180    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `WindowShouldClose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x0` and is now `0x1`. `rip` was `0x55555555e9f7` and is now `0x55555555e9fc`. The instruction is 5 bytes long (`e8 9b 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 616, line 767: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e9fc <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe120     0x7fffffffe120       * rip    0x55555555e9fe     <main.main_Next+7>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
0x7fffffffe150:    0x00007fffffffe180    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e9fc` and is now `0x55555555e9fe`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 616, line 768: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x55555555e9fe <main.main_Next+7>:    jne    0x55555555ea20 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe120     0x7fffffffe120       * rip    0x55555555ea00     <main.main_Next+9>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
0x7fffffffe150:    0x00007fffffffe180    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e9fe` and is now `0x55555555ea00`. The instruction is 2 bytes long (`75 20`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 616, line 769: `call BeginDrawing wrt ..plt`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x55555555ea00 <main.main_Next+9>:    call   0x555555577f80 <BeginDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x5555556517d8     93824993269720         r12 0x7fffffffe258     140737488347736        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe020     140737488347168        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe120     0x7fffffffe120       * rip    0x55555555ea05     <main.main_Next+14>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
0x7fffffffe150:    0x00007fffffffe180    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f80000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f80000000000000, 0x0}, uint128 = 0x3f80000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `BeginDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xe3830d20` and is now `0x0`. `rdx` was `0x71c18690` and is now `0x5555556517d8`. `rsi` was `0xbeeb8da01859f727` and is now `0x0`. `rdi` was `0x3c` and is now `0x7fffffffe020`. `r8` was `0x910a2dedab16071a` and is now `0x0`. `r9` was `0x94d049bb133111eb` and is now `0x0`. `r10` was `0x1` and is now `0x0`. `r11` was `0x202` and is now `0x0`. `rip` was `0x55555555ea00` and is now `0x55555555ea05`. The instruction is 5 bytes long (`e8 7b 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 616, line 770: `mov edi, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555ea05 <main.main_Next+14>:    mov    edi,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x5555556517d8     93824993269720         r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0xff0e0c08         4279110664             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe120     0x7fffffffe120       * rip    0x55555555ea0a     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
0x7fffffffe150:    0x00007fffffffe180    0x00007ffff7ab3eff
```

- **What:** It puts the number `0xff0e0c08` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe020` (with a sign that is -8160). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe020` and is now `0xff0e0c08`. `rip` was `0x55555555ea05` and is now `0x55555555ea0a`. The instruction is 5 bytes long (`bf 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 616, line 771: `call ClearBackground wrt ..plt`

*fill the window*

```text
(gdb) x/i $rip
=> 0x55555555ea0a <main.main_Next+19>:    call   0x555555577f10 <ClearBackground>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffdf50     140737488346960        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe120     0x7fffffffe120       * rip    0x55555555ea0f     <main.main_Next+24>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
0x7fffffffe150:    0x00007fffffffe180    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xdfb0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xdfb0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffdfb0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffdfb0, 0x7ffff4dbe82f}, v16_int8 = {0xb0, 0xdf, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xdfb0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffdfb0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffdfb0, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffdfb0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4700, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4700, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47000000, 0x0, 0x0, 0x0}, v2_double = {0x47000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4700, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47000000, 0x0, 0x0, 0x0}, v2_int64 = {0x47000000, 0x0}, uint128 = 0x47000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v8_half = {0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v4_float = {0x47000000, 0x47000000, 0x47000000, 0x47000000}, v2_double = {0x4700000047000000, 0x4700000047000000}, v16_int8 = {0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47}, v8_int16 = {0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v4_int32 = {0x47000000, 0x47000000, 0x47000000, 0x47000000}, v2_int64 = {0x4700000047000000, 0x4700000047000000}, uint128 = 0x47000000470000004700000047000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v8_half = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v4_float = {0x3f800000, 0x3f800000, 0x3f800000, 0x3f800000}, v2_double = {0x3f8000003f800000, 0x3f8000003f800000}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v4_int32 = {0x3f800000, 0x3f800000, 0x3f800000, 0x3f800000}, v2_int64 = {0x3f8000003f800000, 0x3f8000003f800000}, uint128 = 0x3f8000003f8000003f8000003f800000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7f0000, 0x0, 0x0, 0x0}, v2_double = {0x3f7f0000, 0x0}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7f0000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7f0000, 0x0}, uint128 = 0x3f7f0000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
```

- **What:** It calls a function that we did not write: `ClearBackground wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x2`. `rdx` was `0x5555556517d8` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0xff0e0c08` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffdf50`. `r11` was `0x0` and is now `0x1`. `rip` was `0x55555555ea0a` and is now `0x55555555ea0f`. The instruction is 5 bytes long (`e8 01 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 616, line 772: `call Play`

*one step of the game*

```text
(gdb) x/i $rip
=> 0x55555555ea0f <main.main_Next+24>:    call   0x55555555e7d9 <Play.Play_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffdf50     140737488346960        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe118     0x7fffffffe118       * rip    0x55555555e7d9     <Play.Play_Push_Reg…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe118:    0x000055555555ea14    0x0000000000000000
0x7fffffffe128:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe138:    0x00007fffffffe258    0x00000001ffffe268
0x7fffffffe148:    0x000055555555e9d3    0x00007fffffffe180
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555ea14`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Play`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe120` and is now `0x7fffffffe118`. `rip` was `0x55555555ea0f` and is now `0x55555555e7d9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe118`, holds `14 ea 55 55 55 55 00 00`. As a number that is `0x55555555ea14`.

#### Step 15 of 616, line 530: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e7d9 <Play.Play_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffdf50     140737488346960        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe110     0x7fffffffe110       * rip    0x55555555e7dd     <Play.Play_Push_Reg…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe110:    0x00007fffffffe1d0    0x000055555555ea14
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
```

- **What:** `rsp` held `0x7fffffffe118`. The processor calculates 0x7fffffffe118 − 8 = 0x7fffffffe110 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe118` and is now `0x7fffffffe110`. `rip` was `0x55555555e7d9` and is now `0x55555555e7dd`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 16 of 616, line 531: `cmp dword [State], PLAY`

*is the game running?*

```text
(gdb) x/i $rip
=> 0x55555555e7dd <Play.Play_Push_Registers+4>:    cmp    DWORD PTR [rip+0xe79a7],0x1        # 0x55555564618b
(gdb) x/4xb 0x55555564618b
0x55555564618b:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffdf50     140737488346960        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe110     0x7fffffffe110       * rip    0x55555555e7e4     <Play.Play_Push_Reg…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe110:    0x00007fffffffe1d0    0x000055555555ea14
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
(gdb) x/4xb 0x55555564618b
0x55555564618b:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555564618b`. That is the place that we call `State`. `cmp` compares the memory at `[State]`, which holds `0`, with the number `1`. Secretly it subtracts: 0 − 1 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e7dd` and is now `0x55555555e7e4`. The instruction is 7 bytes long (`83 3d a7 79 0e 00 01`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555564618b` (`State`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 17 of 616, line 532: `je .Play_Run`

*yes, go there*

```text
(gdb) x/i $rip
=> 0x55555555e7e4 <Play.Play_Push_Registers+11>:    je     0x55555555e7fb <Play.Play_Run>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffdf50     140737488346960        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe110     0x7fffffffe110       * rip    0x55555555e7e6     <Play.Play_Push_Reg…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe110:    0x00007fffffffe1d0    0x000055555555ea14
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e7e4` and is now `0x55555555e7e6`. The instruction is 2 bytes long (`74 15`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 616, line 533: `mov edi, SPACE`

*load the key*

```text
(gdb) x/i $rip
=> 0x55555555e7e6 <Play.Play_Push_Registers+13>:    mov    edi,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffdf50     140737488346960        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x20               32                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe110     0x7fffffffe110       * rip    0x55555555e7eb     <Play.Play_Push_Reg…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe110:    0x00007fffffffe1d0    0x000055555555ea14
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
```

- **What:** It puts the number 32 (in hex `0x20`) into `edi`. That fills 4 bytes. Before, `edi` held `0xebd4d3ac`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x20`. `rip` was `0x55555555e7e6` and is now `0x55555555e7eb`. The instruction is 5 bytes long (`bf 20 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 616, line 534: `call IsKeyPressed wrt ..plt`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x55555555e7eb <Play.Play_Push_Registers+18>:    call   0x55555555eb16 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x20               32                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe110     0x7fffffffe110       * rip    0x55555555e7f0     <Play.Play_Push_Reg…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe110:    0x00007fffffffe1d0    0x000055555555ea14
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
```

- **What:** It calls a function that we did not write: `IsKeyPressed wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x7fffffffdf50` and is now `0x555555646358`. `rip` was `0x55555555e7eb` and is now `0x55555555e7f0`. The instruction is 5 bytes long (`e8 26 03 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 616, line 535: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e7f0 <Play.Play_Push_Registers+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x20               32                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe110     0x7fffffffe110       * rip    0x55555555e7f2     <Play.Play_Push_Reg…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe110:    0x00007fffffffe1d0    0x000055555555ea14
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e7f0` and is now `0x55555555e7f2`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 616, line 536: `jz .Play_Pop_Registers`

*yes, wait*

```text
(gdb) x/i $rip
=> 0x55555555e7f2 <Play.Play_Push_Registers+25>:    je     0x55555555e80f <Play.Play_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x20               32                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe110     0x7fffffffe110       * rip    0x55555555e80f     <Play.Play_Pop_Regi…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe110:    0x00007fffffffe1d0    0x000055555555ea14
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Play_Pop_Registers`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555e7f2` and is now `0x55555555e80f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 616, line 545: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e80f <Play.Play_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x20               32                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe118     0x7fffffffe118       * rip    0x55555555e813     <Play.Play_Pop_Regi…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe118:    0x000055555555ea14    0x0000000000000000
0x7fffffffe128:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe138:    0x00007fffffffe258    0x00000001ffffe268
0x7fffffffe148:    0x000055555555e9d3    0x00007fffffffe180
```

- **What:** `rsp` held `0x7fffffffe110`. The processor calculates 0x7fffffffe110 + 8 = 0x7fffffffe118 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe110` and is now `0x7fffffffe118`. `rip` was `0x55555555e80f` and is now `0x55555555e813`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 23 of 616, line 546: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555e813 <Play.Play_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x20               32                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe120     0x7fffffffe120       * rip    0x55555555ea14     <main.main_Next+29>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
0x7fffffffe150:    0x00007fffffffe180    0x00007ffff7ab3eff
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555ea14`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe118` and is now `0x7fffffffe120`. `rip` was `0x55555555e813` and is now `0x55555555ea14`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe118`. There stood `14 ea 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 616, line 773: `call Draw_Game`

*one picture*

```text
(gdb) x/i $rip
=> 0x55555555ea14 <main.main_Next+29>:    call   0x55555555e8df <Draw_Game.Draw_Game_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x20               32                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe118     0x7fffffffe118       * rip    0x55555555e8df     <Draw_Game.Draw_Gam…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe118:    0x000055555555ea19    0x0000000000000000
0x7fffffffe128:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe138:    0x00007fffffffe258    0x00000001ffffe268
0x7fffffffe148:    0x000055555555e9d3    0x00007fffffffe180
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555ea19`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Game`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe120` and is now `0x7fffffffe118`. `rip` was `0x55555555ea14` and is now `0x55555555e8df`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe118`, holds `19 ea 55 55 55 55 00 00`. As a number that is `0x55555555ea19`.

#### Step 25 of 616, line 672: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555e8df <Draw_Game.Draw_Game_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x20               32                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe110     0x7fffffffe110       * rip    0x55555555e8e0     <Draw_Game.Draw_Gam…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
0x7fffffffe140:    0x00000001ffffe268    0x000055555555e9d3
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe118` becomes `0x7fffffffe110`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe118` and is now `0x7fffffffe110`. `rip` was `0x55555555e8df` and is now `0x55555555e8e0`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe110`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 26 of 616, line 673: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555e8e0 <Draw_Game.Draw_Game_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x20               32                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe108     0x7fffffffe108       * rip    0x55555555e8e2     <Draw_Game.Draw_Gam…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe108:    0x00007fffffffe258    0x0000000000000000
0x7fffffffe118:    0x000055555555ea19    0x0000000000000000
0x7fffffffe128:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe138:    0x00007fffffffe258    0x00000001ffffe268
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe110` becomes `0x7fffffffe108`. Then the number `0x7fffffffe258` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe110` and is now `0x7fffffffe108`. `rip` was `0x55555555e8e0` and is now `0x55555555e8e2`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe108`, holds `58 e2 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe258`.

#### Step 27 of 616, line 674: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e8e2 <Draw_Game.Draw_Game_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x20               32                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe100     0x7fffffffe100       * rip    0x55555555e8e6     <Draw_Game.Draw_Gam…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe130:    0x0000000000000001    0x00007fffffffe258
```

- **What:** `rsp` held `0x7fffffffe108`. The processor calculates 0x7fffffffe108 − 8 = 0x7fffffffe100 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe108` and is now `0x7fffffffe100`. `rip` was `0x55555555e8e2` and is now `0x55555555e8e6`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 616, line 675: `call Draw_Map`

*draw all tiles*

```text
(gdb) x/i $rip
=> 0x55555555e8e6 <Draw_Game.Draw_Game_Push_Registers+7>:    call   0x55555555e814 <Draw_Map.Draw_Map_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x20               32                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe0f8     0x7fffffffe0f8       * rip    0x55555555e814     <Draw_Map.Draw_Map_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0f8:    0x000055555555e8eb    0x00007ffff7ffd000
0x7fffffffe108:    0x00007fffffffe258    0x0000000000000000
0x7fffffffe118:    0x000055555555ea19    0x0000000000000000
0x7fffffffe128:    0x00007ffff7a2a601    0x0000000000000001
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555e8eb`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Map`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe100` and is now `0x7fffffffe0f8`. `rip` was `0x55555555e8e6` and is now `0x55555555e814`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe0f8`, holds `eb e8 55 55 55 55 00 00`. As a number that is `0x55555555e8eb`.

#### Step 29 of 616, line 558: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555e814 <Draw_Map.Draw_Map_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x20               32                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe0f0     0x7fffffffe0f0       * rip    0x55555555e815     <Draw_Map.Draw_Map_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe0f8` becomes `0x7fffffffe0f0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe0f8` and is now `0x7fffffffe0f0`. `rip` was `0x55555555e814` and is now `0x55555555e815`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe0f0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 30 of 616, line 559: `xor ebx, ebx`

*begin with tile 0*

```text
(gdb) x/i $rip
=> 0x55555555e815 <Draw_Map.Draw_Map_Push_Registers+1>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x20               32                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0f0     0x7fffffffe0f0       * rip    0x55555555e817     <Draw_Map.Draw_Map_…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555e815` and is now `0x55555555e817`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 616, line 561: `mov edi, ebx`

*load the number of the tile*

```text
(gdb) x/i $rip
=> 0x55555555e817 <Draw_Map.Draw_Map_Next>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0f0     0x7fffffffe0f0       * rip    0x55555555e819     <Draw_Map.Draw_Map_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `0`. Before, `edi` held 32 (in hex `0x20`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x20` and is now `0x0`. `rip` was `0x55555555e817` and is now `0x55555555e819`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 616, line 562: `call Draw_Tile`

*draw it*

```text
(gdb) x/i $rip
=> 0x55555555e819 <Draw_Map.Draw_Map_Next+2>:    call   0x55555555e82a <Draw_Tile.Draw_Tile_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe0e8     0x7fffffffe0e8       * rip    0x55555555e82a     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e8:    0x000055555555e81e    0x0000000000000000
0x7fffffffe0f8:    0x000055555555e8eb    0x00007ffff7ffd000
0x7fffffffe108:    0x00007fffffffe258    0x0000000000000000
0x7fffffffe118:    0x000055555555ea19    0x0000000000000000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555e81e`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Tile`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe0f0` and is now `0x7fffffffe0e8`. `rip` was `0x55555555e819` and is now `0x55555555e82a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe0e8`, holds `1e e8 55 55 55 55 00 00`. As a number that is `0x55555555e81e`.

#### Step 33 of 616, line 580: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e82a <Draw_Tile.Draw_Tile_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e82e     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `rsp` held `0x7fffffffe0e8`. The processor calculates 0x7fffffffe0e8 − 8 = 0x7fffffffe0e0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe0e8` and is now `0x7fffffffe0e0`. `rip` was `0x55555555e82a` and is now `0x55555555e82e`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 34 of 616, line 581: `mov eax, edi`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555e82e <Draw_Tile.Draw_Tile_Push_Registers+4>:    mov    eax,edi
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555646358     93824993223512         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e830     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** It copies 4 bytes from `edi` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `edi` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555e82e` and is now `0x55555555e830`. The instruction is 2 bytes long (`89 f8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 616, line 582: `lea r10, [Map]`

*load address of the map*

```text
(gdb) x/i $rip
=> 0x55555555e830 <Draw_Tile.Draw_Tile_Push_Registers+6>:    lea    r10,[rip+0xebd79]        # 0x55555564a5b0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x55555564a5b0     93824993240496         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e837     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555564a5b0` goes into `r10`.
- **Registers:**  `r10` was `0x555555646358` and is now `0x55555564a5b0`. `rip` was `0x55555555e830` and is now `0x55555555e837`. The instruction is 7 bytes long (`4c 8d 15 79 bd 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 616, line 583: `movzx r10d, byte [r10+rax]`

*load the letter*

```text
(gdb) x/i $rip
=> 0x55555555e837 <Draw_Tile.Draw_Tile_Push_Registers+13>:    movzx  r10d,BYTE PTR [r10+rax*1]
(gdb) x/1xb 0x55555564a5b0
0x55555564a5b0:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e83c     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
(gdb) x/1xb 0x55555564a5b0
0x55555564a5b0:    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x55555564a5b0` and `rax` holds `0`. It calculates `r10+rax` and gets `0x55555564a5b0`. It takes the small number `0` from the memory at `[r10+rax]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r10` was `0x55555564a5b0` and is now `0x0`. `rip` was `0x55555555e837` and is now `0x55555555e83c`. The instruction is 5 bytes long (`45 0f b6 14 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555564a5b0`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 37 of 616, line 584: `lea r11, [Looks]`

*begin with the first look*

```text
(gdb) x/i $rip
=> 0x55555555e83c <Draw_Tile.Draw_Tile_Push_Registers+18>:    lea    r11,[rip+0xe78b2]        # 0x5555556460f5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                    * r11 0x5555556460f5     93824993222901         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e843     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556460f5` goes into `r11`. This is the address of `Looks`.
- **Registers:**  `r11` was `0x1` and is now `0x5555556460f5`. `rip` was `0x55555555e83c` and is now `0x55555555e843`. The instruction is 7 bytes long (`4c 8d 1d b2 78 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 616, line 586: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x55555555e843 <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x5555556460f5
0x5555556460f5:    0x23    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x5555556460f5     93824993222901         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e846     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
(gdb) x/4xb 0x5555556460f5
0x5555556460f5:    0x23    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x5555556460f5`. That is the address: `0x5555556460f5`. That is the place that we call `Looks`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 35 (in hex `0x23`). Secretly it subtracts: 0 − 35 = -35. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e843` and is now `0x55555555e846`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556460f5` (`Looks`): `23 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 35 (in hex `0x23`).

#### Step 39 of 616, line 587: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x55555555e846 <Draw_Tile.Draw_Tile_Search+3>:    je     0x55555555e85a <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x5555556460f5     93824993222901         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e848     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e846` and is now `0x55555555e848`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 616, line 588: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x55555555e848 <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                    * r11 0x555555646101     93824993222913         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e84c     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `r11` held `0x5555556460f5`. The processor calculates 0x5555556460f5 + 12 = 0x555555646101 and puts the result into `r11`.
- **Registers:**  `r11` was `0x5555556460f5` and is now `0x555555646101`. `rip` was `0x55555555e848` and is now `0x55555555e84c`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 616, line 589: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x55555555e84c <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xe78d2]        # 0x555555646125
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555555646125     93824993222949         r11 0x555555646101     93824993222913         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e853     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646125` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rcx` was `0x2` and is now `0x555555646125`. `rip` was `0x55555555e84c` and is now `0x55555555e853`. The instruction is 7 bytes long (`48 8d 0d d2 78 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 616, line 590: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x55555555e853 <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646101     93824993222913         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e856     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `cmp` compares `r11`, which holds `0x555555646101`, with `rcx`, which holds `0x555555646125`. Secretly it subtracts: 0x555555646101 − 0x555555646125 = -36. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e853` and is now `0x55555555e856`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 616, line 591: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x55555555e856 <Draw_Tile.Draw_Tile_Search+19>:    jb     0x55555555e843 <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646101     93824993222913         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e843     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555e856` and is now `0x55555555e843`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 616, line 586: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x55555555e843 <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x555555646101
0x555555646101:    0x6f    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646101     93824993222913         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e846     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
(gdb) x/4xb 0x555555646101
0x555555646101:    0x6f    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x555555646101`. That is the address: `0x555555646101`. That is the place that we call `Looks+12`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 111 (in hex `0x6f`). Secretly it subtracts: 0 − 111 = -111. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e843` and is now `0x55555555e846`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646101` (`Looks+12`): `6f 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 111 (in hex `0x6f`).

#### Step 45 of 616, line 587: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x55555555e846 <Draw_Tile.Draw_Tile_Search+3>:    je     0x55555555e85a <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646101     93824993222913         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e848     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e846` and is now `0x55555555e848`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 616, line 588: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x55555555e848 <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949       * r11 0x55555564610d     93824993222925         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e84c     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `r11` held `0x555555646101`. The processor calculates 0x555555646101 + 12 = 0x55555564610d and puts the result into `r11`.
- **Registers:**  `r11` was `0x555555646101` and is now `0x55555564610d`. `rip` was `0x55555555e848` and is now `0x55555555e84c`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 616, line 589: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x55555555e84c <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xe78d2]        # 0x555555646125
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x55555564610d     93824993222925         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e853     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646125` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x55555555e84c` and is now `0x55555555e853`. The instruction is 7 bytes long (`48 8d 0d d2 78 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 616, line 590: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x55555555e853 <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x55555564610d     93824993222925         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e856     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `cmp` compares `r11`, which holds `0x55555564610d`, with `rcx`, which holds `0x555555646125`. Secretly it subtracts: 0x55555564610d − 0x555555646125 = -24. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e853` and is now `0x55555555e856`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 616, line 591: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x55555555e856 <Draw_Tile.Draw_Tile_Search+19>:    jb     0x55555555e843 <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x55555564610d     93824993222925         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e843     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555e856` and is now `0x55555555e843`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 616, line 586: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x55555555e843 <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x55555564610d
0x55555564610d:    0x45    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x55555564610d     93824993222925         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e846     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
(gdb) x/4xb 0x55555564610d
0x55555564610d:    0x45    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x55555564610d`. That is the address: `0x55555564610d`. That is the place that we call `Looks+24`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 69 (in hex `0x45`). Secretly it subtracts: 0 − 69 = -69. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e843` and is now `0x55555555e846`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555564610d` (`Looks+24`): `45 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 69 (in hex `0x45`).

#### Step 51 of 616, line 587: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x55555555e846 <Draw_Tile.Draw_Tile_Search+3>:    je     0x55555555e85a <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x55555564610d     93824993222925         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e848     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e846` and is now `0x55555555e848`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 616, line 588: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x55555555e848 <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949       * r11 0x555555646119     93824993222937         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e84c     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `r11` held `0x55555564610d`. The processor calculates 0x55555564610d + 12 = 0x555555646119 and puts the result into `r11`.
- **Registers:**  `r11` was `0x55555564610d` and is now `0x555555646119`. `rip` was `0x55555555e848` and is now `0x55555555e84c`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 616, line 589: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x55555555e84c <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xe78d2]        # 0x555555646125
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646119     93824993222937         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e853     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646125` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x55555555e84c` and is now `0x55555555e853`. The instruction is 7 bytes long (`48 8d 0d d2 78 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 616, line 590: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x55555555e853 <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646119     93824993222937         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e856     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `cmp` compares `r11`, which holds `0x555555646119`, with `rcx`, which holds `0x555555646125`. Secretly it subtracts: 0x555555646119 − 0x555555646125 = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e853` and is now `0x55555555e856`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 616, line 591: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x55555555e856 <Draw_Tile.Draw_Tile_Search+19>:    jb     0x55555555e843 <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646119     93824993222937         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e843     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555e856` and is now `0x55555555e843`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 616, line 586: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x55555555e843 <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x555555646119
0x555555646119:    0x4f    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646119     93824993222937         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e846     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
(gdb) x/4xb 0x555555646119
0x555555646119:    0x4f    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x555555646119`. That is the address: `0x555555646119`. That is the place that we call `Looks+36`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 79 (in hex `0x4f`). Secretly it subtracts: 0 − 79 = -79. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e843` and is now `0x55555555e846`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646119` (`Looks+36`): `4f 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 79 (in hex `0x4f`).

#### Step 57 of 616, line 587: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x55555555e846 <Draw_Tile.Draw_Tile_Search+3>:    je     0x55555555e85a <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646119     93824993222937         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e848     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e846` and is now `0x55555555e848`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 616, line 588: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x55555555e848 <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949       * r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e84c     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `r11` held `0x555555646119`. The processor calculates 0x555555646119 + 12 = 0x555555646125 and puts the result into `r11`.
- **Registers:**  `r11` was `0x555555646119` and is now `0x555555646125`. `rip` was `0x55555555e848` and is now `0x55555555e84c`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 616, line 589: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x55555555e84c <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xe78d2]        # 0x555555646125
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e853     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646125` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x55555555e84c` and is now `0x55555555e853`. The instruction is 7 bytes long (`48 8d 0d d2 78 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 616, line 590: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x55555555e853 <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e856     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `cmp` compares `r11`, which holds `0x555555646125`, with `rcx`, which holds `0x555555646125`. Secretly it subtracts: 0x555555646125 − 0x555555646125 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e853` and is now `0x55555555e856`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 616, line 591: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x55555555e856 <Draw_Tile.Draw_Tile_Search+19>:    jb     0x55555555e843 <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e858     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e856` and is now `0x55555555e858`. The instruction is 2 bytes long (`72 eb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 616, line 592: `jmp .Draw_Tile_Pop_Registers`

*this letter is not drawn*

```text
(gdb) x/i $rip
=> 0x55555555e858 <Draw_Tile.Draw_Tile_Search+21>:    jmp    0x55555555e88f <Draw_Tile.Draw_Tile_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e88f     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** This jump asks nothing. It always goes to `.Draw_Tile_Pop_Registers`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555e858` and is now `0x55555555e88f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 616, line 611: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e88f <Draw_Tile.Draw_Tile_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe0e8     0x7fffffffe0e8       * rip    0x55555555e893     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e8:    0x000055555555e81e    0x0000000000000000
0x7fffffffe0f8:    0x000055555555e8eb    0x00007ffff7ffd000
0x7fffffffe108:    0x00007fffffffe258    0x0000000000000000
0x7fffffffe118:    0x000055555555ea19    0x0000000000000000
```

- **What:** `rsp` held `0x7fffffffe0e0`. The processor calculates 0x7fffffffe0e0 + 8 = 0x7fffffffe0e8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe0e0` and is now `0x7fffffffe0e8`. `rip` was `0x55555555e88f` and is now `0x55555555e893`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 64 of 616, line 612: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555e893 <Draw_Tile.Draw_Tile_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe0f0     0x7fffffffe0f0       * rip    0x55555555e81e     <Draw_Map.Draw_Map_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555e81e`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe0e8` and is now `0x7fffffffe0f0`. `rip` was `0x55555555e893` and is now `0x55555555e81e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe0e8`. There stood `1e e8 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 65 of 616, line 563: `inc ebx`

*go to the next tile*

```text
(gdb) x/i $rip
=> 0x55555555e81e <Draw_Map.Draw_Map_Next+7>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
* rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0f0     0x7fffffffe0f0       * rip    0x55555555e820     <Draw_Map.Draw_Map_…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x55555555e81e` and is now `0x55555555e820`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 616, line 564: `cmp ebx, COLUMNS*ROWS`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x55555555e820 <Draw_Map.Draw_Map_Next+9>:    cmp    ebx,0xdc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0f0     0x7fffffffe0f0       * rip    0x55555555e826     <Draw_Map.Draw_Map_…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number 220 (in hex `0xdc`). Secretly it subtracts: 1 − 220 = -219. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e820` and is now `0x55555555e826`. The instruction is 6 bytes long (`81 fb dc 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 616, line 565: `jl .Draw_Map_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x55555555e826 <Draw_Map.Draw_Map_Next+15>:    jl     0x55555555e817 <Draw_Map.Draw_Map_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0f0     0x7fffffffe0f0       * rip    0x55555555e817     <Draw_Map.Draw_Map_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Map_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555e826` and is now `0x55555555e817`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 616, line 561: `mov edi, ebx`

*load the number of the tile*

```text
(gdb) x/i $rip
=> 0x55555555e817 <Draw_Map.Draw_Map_Next>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0f0     0x7fffffffe0f0       * rip    0x55555555e819     <Draw_Map.Draw_Map_…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
0x7fffffffe120:    0x0000000000000000    0x00007ffff7a2a601
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `1`. Before, `edi` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x0` and is now `0x1`. `rip` was `0x55555555e817` and is now `0x55555555e819`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 616, line 562: `call Draw_Tile`

*draw it*

```text
(gdb) x/i $rip
=> 0x55555555e819 <Draw_Map.Draw_Map_Next+2>:    call   0x55555555e82a <Draw_Tile.Draw_Tile_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe0e8     0x7fffffffe0e8       * rip    0x55555555e82a     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e8:    0x000055555555e81e    0x0000000000000000
0x7fffffffe0f8:    0x000055555555e8eb    0x00007ffff7ffd000
0x7fffffffe108:    0x00007fffffffe258    0x0000000000000000
0x7fffffffe118:    0x000055555555ea19    0x0000000000000000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555e81e`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Tile`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe0f0` and is now `0x7fffffffe0e8`. `rip` was `0x55555555e819` and is now `0x55555555e82a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe0e8`, holds `1e e8 55 55 55 55 00 00`. As a number that is `0x55555555e81e`.

#### Step 70 of 616, line 580: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e82a <Draw_Tile.Draw_Tile_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e82e     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `rsp` held `0x7fffffffe0e8`. The processor calculates 0x7fffffffe0e8 − 8 = 0x7fffffffe0e0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe0e8` and is now `0x7fffffffe0e0`. `rip` was `0x55555555e82a` and is now `0x55555555e82e`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 71 of 616, line 581: `mov eax, edi`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555e82e <Draw_Tile.Draw_Tile_Push_Registers+4>:    mov    eax,edi
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e830     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** It copies 4 bytes from `edi` into `eax`. The number is `1`. Before, `eax` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x55555555e82e` and is now `0x55555555e830`. The instruction is 2 bytes long (`89 f8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 616, line 582: `lea r10, [Map]`

*load address of the map*

```text
(gdb) x/i $rip
=> 0x55555555e830 <Draw_Tile.Draw_Tile_Push_Registers+6>:    lea    r10,[rip+0xebd79]        # 0x55555564a5b0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                    * r10 0x55555564a5b0     93824993240496         ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e837     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555564a5b0` goes into `r10`.
- **Registers:**  `r10` was `0x0` and is now `0x55555564a5b0`. `rip` was `0x55555555e830` and is now `0x55555555e837`. The instruction is 7 bytes long (`4c 8d 15 79 bd 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 616, line 583: `movzx r10d, byte [r10+rax]`

*load the letter*

```text
(gdb) x/i $rip
=> 0x55555555e837 <Draw_Tile.Draw_Tile_Push_Registers+13>:    movzx  r10d,BYTE PTR [r10+rax*1]
(gdb) x/1xb 0x55555564a5b1
0x55555564a5b1:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                    * r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646125     93824993222949         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e83c     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
(gdb) x/1xb 0x55555564a5b1
0x55555564a5b1:    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x55555564a5b0` and `rax` holds `1`. It calculates `r10+rax` and gets `0x55555564a5b1`. It takes the small number `0` from the memory at `[r10+rax]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r10` was `0x55555564a5b0` and is now `0x0`. `rip` was `0x55555555e837` and is now `0x55555555e83c`. The instruction is 5 bytes long (`45 0f b6 14 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555564a5b1`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 74 of 616, line 584: `lea r11, [Looks]`

*begin with the first look*

```text
(gdb) x/i $rip
=> 0x55555555e83c <Draw_Tile.Draw_Tile_Push_Registers+18>:    lea    r11,[rip+0xe78b2]        # 0x5555556460f5
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949       * r11 0x5555556460f5     93824993222901         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e843     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556460f5` goes into `r11`. This is the address of `Looks`.
- **Registers:**  `r11` was `0x555555646125` and is now `0x5555556460f5`. `rip` was `0x55555555e83c` and is now `0x55555555e843`. The instruction is 7 bytes long (`4c 8d 1d b2 78 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 616, line 586: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x55555555e843 <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x5555556460f5
0x5555556460f5:    0x23    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x5555556460f5     93824993222901         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e846     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
(gdb) x/4xb 0x5555556460f5
0x5555556460f5:    0x23    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x5555556460f5`. That is the address: `0x5555556460f5`. That is the place that we call `Looks`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 35 (in hex `0x23`). Secretly it subtracts: 0 − 35 = -35. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e843` and is now `0x55555555e846`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556460f5` (`Looks`): `23 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 35 (in hex `0x23`).

#### Step 76 of 616, line 587: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x55555555e846 <Draw_Tile.Draw_Tile_Search+3>:    je     0x55555555e85a <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x5555556460f5     93824993222901         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e848     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e846` and is now `0x55555555e848`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 616, line 588: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x55555555e848 <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949       * r11 0x555555646101     93824993222913         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e84c     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `r11` held `0x5555556460f5`. The processor calculates 0x5555556460f5 + 12 = 0x555555646101 and puts the result into `r11`.
- **Registers:**  `r11` was `0x5555556460f5` and is now `0x555555646101`. `rip` was `0x55555555e848` and is now `0x55555555e84c`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 616, line 589: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x55555555e84c <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xe78d2]        # 0x555555646125
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646101     93824993222913         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e853     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646125` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x55555555e84c` and is now `0x55555555e853`. The instruction is 7 bytes long (`48 8d 0d d2 78 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 616, line 590: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x55555555e853 <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646101     93824993222913         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e856     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `cmp` compares `r11`, which holds `0x555555646101`, with `rcx`, which holds `0x555555646125`. Secretly it subtracts: 0x555555646101 − 0x555555646125 = -36. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e853` and is now `0x55555555e856`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 616, line 591: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x55555555e856 <Draw_Tile.Draw_Tile_Search+19>:    jb     0x55555555e843 <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646101     93824993222913         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e843     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555e856` and is now `0x55555555e843`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 616, line 586: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x55555555e843 <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x555555646101
0x555555646101:    0x6f    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646101     93824993222913         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e846     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
(gdb) x/4xb 0x555555646101
0x555555646101:    0x6f    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x555555646101`. That is the address: `0x555555646101`. That is the place that we call `Looks+12`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 111 (in hex `0x6f`). Secretly it subtracts: 0 − 111 = -111. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e843` and is now `0x55555555e846`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646101` (`Looks+12`): `6f 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 111 (in hex `0x6f`).

#### Step 82 of 616, line 587: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x55555555e846 <Draw_Tile.Draw_Tile_Search+3>:    je     0x55555555e85a <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x555555646101     93824993222913         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e848     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e846` and is now `0x55555555e848`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 616, line 588: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x55555555e848 <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949       * r11 0x55555564610d     93824993222925         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e84c     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `r11` held `0x555555646101`. The processor calculates 0x555555646101 + 12 = 0x55555564610d and puts the result into `r11`.
- **Registers:**  `r11` was `0x555555646101` and is now `0x55555564610d`. `rip` was `0x55555555e848` and is now `0x55555555e84c`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 616, line 589: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x55555555e84c <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xe78d2]        # 0x555555646125
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555646125     93824993222949         r11 0x55555564610d     93824993222925         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe258     140737488347736        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe1d0     0x7fffffffe1d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe0e0     0x7fffffffe0e0       * rip    0x55555555e853     <Draw_Tile.Draw_Til…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe0e0:    0x0000000000000000    0x000055555555e81e
0x7fffffffe0f0:    0x0000000000000000    0x000055555555e8eb
0x7fffffffe100:    0x00007ffff7ffd000    0x00007fffffffe258
0x7fffffffe110:    0x0000000000000000    0x000055555555ea19
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646125` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x55555555e84c` and is now `0x55555555e853`. The instruction is 7 bytes long (`48 8d 0d d2 78 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 119 to 150 of the 636 steps of `clock`.** You find all of them in the extra book [49-game2d.pdf](../textbook/steps/49-game2d.pdf).

**This page shows the steps 1 to 84 of the 616 steps of `game`.** You find all of them in the extra book [49-game2d.pdf](../textbook/steps/49-game2d.pdf).

---

## More Programs

The extra book [49-game2d.pdf](../textbook/steps/49-game2d.pdf) shows the steps of the other programs of this chapter, too: `broken` (910), `fixed` (1028), `gold` (636), `hunt` (654), `key` (652), `record` (671).

[Back to Week 70](WEEK070.md)
