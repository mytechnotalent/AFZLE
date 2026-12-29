# Week 67a: Every Line and Every Step in GDB

This is the second notebook of [Week 67](WEEK067.md), *A Window with raylib: Colors, Layers and Pictures from Data*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 66a](../WEEK066/WEEK066a.md) has stopped. There you also find the source code of `colors`, and the way into `gdb`.

#### Step 29 of 152, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x55555555e488 <Draw_Band.Draw_Band_Push_Registers+40>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120       * r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e48b     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x55555555e488` and is now `0x55555555e48b`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 152, line 66: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e48b <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e48f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4da    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f0`. The processor calculates 0x7fffffffe7f0 + 8 = 0x7fffffffe7f8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7f0` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e48b` and is now `0x55555555e48f`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 31 of 152, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555e48f <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4da     <main.main_Column+8>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555e4da`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe800`. `rip` was `0x55555555e48f` and is now `0x55555555e4da`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7f8`. There stood `da e4 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 32 of 152, line 100: `mov r12d, ebx`

*load the brightness*

```text
(gdb) x/i $rip
=> 0x55555555e4da <main.main_Column+8>:    mov    r12d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120       * r12 0x0                0                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4dd     <main.main_Column+1…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r12d`. The number is `0`. Before, `r12d` held `0xff000000`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xff000000` and is now `0x0`. `rip` was `0x55555555e4da` and is now `0x55555555e4dd`. The instruction is 3 bytes long (`41 89 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 152, line 101: `shl r12d, 8`

*green is byte 1*

```text
(gdb) x/i $rip
=> 0x55555555e4dd <main.main_Column+11>:    shl    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4e1     <main.main_Column+1…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It moves all bits of `r12d` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 before = 00000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rip` was `0x55555555e4dd` and is now `0x55555555e4e1`. The instruction is 4 bytes long (`41 c1 e4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 152, line 102: `call Draw_Band`

*band 1*

```text
(gdb) x/i $rip
=> 0x55555555e4e1 <main.main_Column+15>:    call   0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e460     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4e6    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555e4e6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe800` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e4e1` and is now `0x55555555e460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7f8`, holds `e6 e4 55 55 55 55 00 00`. As a number that is `0x55555555e4e6`.

#### Step 35 of 152, line 55: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e464     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f8`. The processor calculates 0x7fffffffe7f8 − 8 = 0x7fffffffe7f0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe7f0`. `rip` was `0x55555555e460` and is now `0x55555555e464`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 36 of 152, line 56: `lea edi, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e464 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    edi,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e468     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `rbx` holds `0`. The result 64 (in hex `0x40`) goes into `edi`.
- **Registers:**  `rdi` was `0x555555651468` and is now `0x40`. `rip` was `0x55555555e464` and is now `0x55555555e468`. The instruction is 4 bytes long (`8d 7c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 152, line 57: `imul esi, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e468 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   esi,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
* rsi 0x50               80                     r13 0x1                1                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46c     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 1 × 80 = 80. The result goes into `esi`.
- **Registers:**  `rsi` was `0x555557d8e440` and is now `0x50`. `rip` was `0x55555555e468` and is now `0x55555555e46c`. The instruction is 4 bytes long (`41 6b f5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 152, line 58: `add esi, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x55555555e46c <Draw_Band.Draw_Band_Push_Registers+12>:    add    esi,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
* rsi 0x7d               125                    r13 0x1                1                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `esi` held 80 (in hex `0x50`). The processor calculates 80 + 45 = 125 and puts the result into `esi`.
- **Registers:**  `rsi` was `0x50` and is now `0x7d`. `rip` was `0x55555555e46c` and is now `0x55555555e46f`. The instruction is 3 bytes long (`83 c6 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 152, line 59: `mov edx, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e46f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    edx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x2                2                      r12 0x0                0                      es     0x0                0
  rsi 0x7d               125                    r13 0x1                1                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e474     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `edx`. That fills 4 bytes. Before, `edx` held `0x57d8e440`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555557d8e440` and is now `0x2`. `rip` was `0x55555555e46f` and is now `0x55555555e474`. The instruction is 5 bytes long (`ba 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 152, line 60: `mov ecx, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e474 <Draw_Band.Draw_Band_Push_Registers+20>:    mov    ecx,0x46
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0x0                0                      es     0x0                0
  rsi 0x7d               125                    r13 0x1                1                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e479     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x46`. `rip` was `0x55555555e474` and is now `0x55555555e479`. The instruction is 5 bytes long (`b9 46 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 152, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x55555555e479 <Draw_Band.Draw_Band_Push_Registers+25>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                    * r12 0xff000000         4278190080             es     0x0                0
  rsi 0x7d               125                    r13 0x1                1                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e480     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0000 0000 0000 0000 0000 result = -16777216`
- **Registers:**  `r12` was `0x0` and is now `0xff000000`. `rip` was `0x55555555e479` and is now `0x55555555e480`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 152, line 62: `mov r8d, r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e480 <Draw_Band.Draw_Band_Push_Registers+32>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0xff000000         4278190080             es     0x0                0
  rsi 0x7d               125                    r13 0x1                1                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e483     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0xff000000         4278190080             eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `0xff000000` (with a sign that is -16777216). Before, `r8d` held `0x57defd00`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x555557defd00` and is now `0xff000000`. `rip` was `0x55555555e480` and is now `0x55555555e483`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 152, line 63: `call DrawRectangle wrt ..plt`

*draw the column*

```text
(gdb) x/i $rip
=> 0x55555555e483 <Draw_Band.Draw_Band_Push_Registers+35>:    call   0x5555555a0370 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e488     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x46` and is now `0x0`. `rdx` was `0x2` and is now `0x555557d8e440`. `rsi` was `0x7d` and is now `0x555557d8e440`. `rdi` was `0x40` and is now `0x555555651468`. `r8` was `0xff000000` and is now `0x555557defd00`. `rip` was `0x55555555e483` and is now `0x55555555e488`. The instruction is 5 bytes long (`e8 e8 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 152, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x55555555e488 <Draw_Band.Draw_Band_Push_Registers+40>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120       * r13 0x2                2                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e48b     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r13` was `0x1` and is now `0x2`. `rip` was `0x55555555e488` and is now `0x55555555e48b`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 152, line 66: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e48b <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e48f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4e6    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f0`. The processor calculates 0x7fffffffe7f0 + 8 = 0x7fffffffe7f8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7f0` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e48b` and is now `0x55555555e48f`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 46 of 152, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555e48f <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4e6     <main.main_Column+2…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555e4e6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe800`. `rip` was `0x55555555e48f` and is now `0x55555555e4e6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7f8`. There stood `e6 e4 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 47 of 152, line 103: `mov r12d, ebx`

*load the brightness*

```text
(gdb) x/i $rip
=> 0x55555555e4e6 <main.main_Column+20>:    mov    r12d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120       * r12 0x0                0                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4e9     <main.main_Column+2…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r12d`. The number is `0`. Before, `r12d` held `0xff000000`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xff000000` and is now `0x0`. `rip` was `0x55555555e4e6` and is now `0x55555555e4e9`. The instruction is 3 bytes long (`41 89 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 152, line 104: `shl r12d, 16`

*blue is byte 2*

```text
(gdb) x/i $rip
=> 0x55555555e4e9 <main.main_Column+23>:    shl    r12d,0x10
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4ed     <main.main_Column+2…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It moves all bits of `r12d` 16 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 before = 00000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rip` was `0x55555555e4e9` and is now `0x55555555e4ed`. The instruction is 4 bytes long (`41 c1 e4 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 152, line 105: `call Draw_Band`

*band 2*

```text
(gdb) x/i $rip
=> 0x55555555e4ed <main.main_Column+27>:    call   0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e460     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4f2    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555e4f2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe800` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e4ed` and is now `0x55555555e460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7f8`, holds `f2 e4 55 55 55 55 00 00`. As a number that is `0x55555555e4f2`.

#### Step 50 of 152, line 55: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e464     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f8`. The processor calculates 0x7fffffffe7f8 − 8 = 0x7fffffffe7f0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe7f0`. `rip` was `0x55555555e460` and is now `0x55555555e464`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 152, line 56: `lea edi, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e464 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    edi,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
* rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e468     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `rbx` holds `0`. The result 64 (in hex `0x40`) goes into `edi`.
- **Registers:**  `rdi` was `0x555555651468` and is now `0x40`. `rip` was `0x55555555e464` and is now `0x55555555e468`. The instruction is 4 bytes long (`8d 7c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 152, line 57: `imul esi, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e468 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   esi,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
* rsi 0xa0               160                    r13 0x2                2                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46c     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 2 × 80 = 160. The result goes into `esi`.
- **Registers:**  `rsi` was `0x555557d8e440` and is now `0xa0`. `rip` was `0x55555555e468` and is now `0x55555555e46c`. The instruction is 4 bytes long (`41 6b f5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 152, line 58: `add esi, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x55555555e46c <Draw_Band.Draw_Band_Push_Registers+12>:    add    esi,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
* rsi 0xcd               205                    r13 0x2                2                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `esi` held 160 (in hex `0xa0`). The processor calculates 160 + 45 = 205 and puts the result into `esi`.
- **Registers:**  `rsi` was `0xa0` and is now `0xcd`. `rip` was `0x55555555e46c` and is now `0x55555555e46f`. The instruction is 3 bytes long (`83 c6 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 152, line 59: `mov edx, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e46f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    edx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x2                2                      r12 0x0                0                      es     0x0                0
  rsi 0xcd               205                    r13 0x2                2                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e474     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `edx`. That fills 4 bytes. Before, `edx` held `0x57d8e440`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555557d8e440` and is now `0x2`. `rip` was `0x55555555e46f` and is now `0x55555555e474`. The instruction is 5 bytes long (`ba 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 152, line 60: `mov ecx, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e474 <Draw_Band.Draw_Band_Push_Registers+20>:    mov    ecx,0x46
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0x0                0                      es     0x0                0
  rsi 0xcd               205                    r13 0x2                2                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e479     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x46`. `rip` was `0x55555555e474` and is now `0x55555555e479`. The instruction is 5 bytes long (`b9 46 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 152, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x55555555e479 <Draw_Band.Draw_Band_Push_Registers+25>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                    * r12 0xff000000         4278190080             es     0x0                0
  rsi 0xcd               205                    r13 0x2                2                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e480     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0000 0000 0000 0000 0000 result = -16777216`
- **Registers:**  `r12` was `0x0` and is now `0xff000000`. `rip` was `0x55555555e479` and is now `0x55555555e480`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 152, line 62: `mov r8d, r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e480 <Draw_Band.Draw_Band_Push_Registers+32>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0xff000000         4278190080             es     0x0                0
  rsi 0xcd               205                    r13 0x2                2                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e483     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0xff000000         4278190080             eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `0xff000000` (with a sign that is -16777216). Before, `r8d` held `0x57defd00`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x555557defd00` and is now `0xff000000`. `rip` was `0x55555555e480` and is now `0x55555555e483`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 152, line 63: `call DrawRectangle wrt ..plt`

*draw the column*

```text
(gdb) x/i $rip
=> 0x55555555e483 <Draw_Band.Draw_Band_Push_Registers+35>:    call   0x5555555a0370 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
* rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e488     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x46` and is now `0x0`. `rdx` was `0x2` and is now `0x555557d8e440`. `rsi` was `0xcd` and is now `0x555557d8e440`. `rdi` was `0x40` and is now `0x555555651468`. `r8` was `0xff000000` and is now `0x555557defd00`. `rip` was `0x55555555e483` and is now `0x55555555e488`. The instruction is 5 bytes long (`e8 e8 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 152, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x55555555e488 <Draw_Band.Draw_Band_Push_Registers+40>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120       * r13 0x3                3                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e48b     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r13` was `0x2` and is now `0x3`. `rip` was `0x55555555e488` and is now `0x55555555e48b`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 152, line 66: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e48b <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x3                3                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e48f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4f2    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f0`. The processor calculates 0x7fffffffe7f0 + 8 = 0x7fffffffe7f8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7f0` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e48b` and is now `0x55555555e48f`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 61 of 152, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555e48f <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x3                3                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4f2     <main.main_Column+3…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555e4f2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe800`. `rip` was `0x55555555e48f` and is now `0x55555555e4f2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7f8`. There stood `f2 e4 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 62 of 152, line 106: `imul r12d, ebx, 0x010101`

*the same in all three bytes*

```text
(gdb) x/i $rip
=> 0x55555555e4f2 <main.main_Column+32>:    imul   r12d,ebx,0x10101
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120       * r12 0x0                0                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x3                3                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4f9     <main.main_Column+3…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 0 × 65793 = 0. The result goes into `r12d`.
- **Registers:**  `r12` was `0xff000000` and is now `0x0`. `rip` was `0x55555555e4f2` and is now `0x55555555e4f9`. The instruction is 7 bytes long (`44 69 e3 01 01 01 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 152, line 107: `call Draw_Band`

*band 3*

```text
(gdb) x/i $rip
=> 0x55555555e4f9 <main.main_Column+39>:    call   0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x3                3                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e460     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4fe    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555e4fe`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe800` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e4f9` and is now `0x55555555e460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7f8`, holds `fe e4 55 55 55 55 00 00`. As a number that is `0x55555555e4fe`.

#### Step 64 of 152, line 55: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x3                3                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e464     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f8`. The processor calculates 0x7fffffffe7f8 − 8 = 0x7fffffffe7f0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe7f0`. `rip` was `0x55555555e460` and is now `0x55555555e464`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 65 of 152, line 56: `lea edi, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e464 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    edi,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x3                3                      fs     0x0                0
* rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e468     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `rbx` holds `0`. The result 64 (in hex `0x40`) goes into `edi`.
- **Registers:**  `rdi` was `0x555555651468` and is now `0x40`. `rip` was `0x55555555e464` and is now `0x55555555e468`. The instruction is 4 bytes long (`8d 7c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 152, line 57: `imul esi, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e468 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   esi,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
* rsi 0xf0               240                    r13 0x3                3                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46c     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 3 × 80 = 240. The result goes into `esi`.
- **Registers:**  `rsi` was `0x555557d8e440` and is now `0xf0`. `rip` was `0x55555555e468` and is now `0x55555555e46c`. The instruction is 4 bytes long (`41 6b f5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 152, line 58: `add esi, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x55555555e46c <Draw_Band.Draw_Band_Push_Registers+12>:    add    esi,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
* rsi 0x11d              285                    r13 0x3                3                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `esi` held 240 (in hex `0xf0`). The processor calculates 240 + 45 = 285 and puts the result into `esi`.
- **Registers:**  `rsi` was `0xf0` and is now `0x11d`. `rip` was `0x55555555e46c` and is now `0x55555555e46f`. The instruction is 3 bytes long (`83 c6 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 152, line 59: `mov edx, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e46f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    edx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x2                2                      r12 0x0                0                      es     0x0                0
  rsi 0x11d              285                    r13 0x3                3                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e474     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `edx`. That fills 4 bytes. Before, `edx` held `0x57d8e440`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555557d8e440` and is now `0x2`. `rip` was `0x55555555e46f` and is now `0x55555555e474`. The instruction is 5 bytes long (`ba 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 152, line 60: `mov ecx, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e474 <Draw_Band.Draw_Band_Push_Registers+20>:    mov    ecx,0x46
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0x0                0                      es     0x0                0
  rsi 0x11d              285                    r13 0x3                3                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e479     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x46`. `rip` was `0x55555555e474` and is now `0x55555555e479`. The instruction is 5 bytes long (`b9 46 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 152, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x55555555e479 <Draw_Band.Draw_Band_Push_Registers+25>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                    * r12 0xff000000         4278190080             es     0x0                0
  rsi 0x11d              285                    r13 0x3                3                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e480     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0000 0000 0000 0000 0000 result = -16777216`
- **Registers:**  `r12` was `0x0` and is now `0xff000000`. `rip` was `0x55555555e479` and is now `0x55555555e480`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 152, line 62: `mov r8d, r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e480 <Draw_Band.Draw_Band_Push_Registers+32>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0xff000000         4278190080             es     0x0                0
  rsi 0x11d              285                    r13 0x3                3                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e483     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0xff000000         4278190080             eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `0xff000000` (with a sign that is -16777216). Before, `r8d` held `0x57defd00`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x555557defd00` and is now `0xff000000`. `rip` was `0x55555555e480` and is now `0x55555555e483`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 152, line 63: `call DrawRectangle wrt ..plt`

*draw the column*

```text
(gdb) x/i $rip
=> 0x55555555e483 <Draw_Band.Draw_Band_Push_Registers+35>:    call   0x5555555a0370 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x3                3                      fs     0x0                0
* rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e488     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x46` and is now `0x0`. `rdx` was `0x2` and is now `0x555557d8e440`. `rsi` was `0x11d` and is now `0x555557d8e440`. `rdi` was `0x40` and is now `0x555555651468`. `r8` was `0xff000000` and is now `0x555557defd00`. `rip` was `0x55555555e483` and is now `0x55555555e488`. The instruction is 5 bytes long (`e8 e8 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 152, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x55555555e488 <Draw_Band.Draw_Band_Push_Registers+40>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120       * r13 0x4                4                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e48b     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r13` was `0x3` and is now `0x4`. `rip` was `0x55555555e488` and is now `0x55555555e48b`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 152, line 66: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e48b <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x4                4                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e48f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4fe    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f0`. The processor calculates 0x7fffffffe7f0 + 8 = 0x7fffffffe7f8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7f0` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e48b` and is now `0x55555555e48f`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 75 of 152, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555e48f <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x4                4                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4fe     <main.main_Column+4…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555e4fe`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe800`. `rip` was `0x55555555e48f` and is now `0x55555555e4fe`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7f8`. There stood `fe e4 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 76 of 152, line 108: `xor r13d, r13d`

*back to the first band*

```text
(gdb) x/i $rip
=> 0x55555555e4fe <main.main_Column+44>:    xor    r13d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120       * r13 0x0                0                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e501     <main.main_Column+4…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r13d`. Before, it held `4`.
- **Registers:**  `r13` was `0x4` and is now `0x0`. `rip` was `0x55555555e4fe` and is now `0x55555555e501`. The instruction is 3 bytes long (`45 31 ed`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 152, line 109: `inc ebx`

*a little brighter*

```text
(gdb) x/i $rip
=> 0x55555555e501 <main.main_Column+47>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x0                0                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e503     <main.main_Column+4…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x55555555e501` and is now `0x55555555e503`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 152, line 110: `cmp ebx, 256`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x55555555e503 <main.main_Column+49>:    cmp    ebx,0x100
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x0                0                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e509     <main.main_Column+5…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number 256 (in hex `0x100`). Secretly it subtracts: 1 − 256 = -255. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e503` and is now `0x55555555e509`. The instruction is 6 bytes long (`81 fb 00 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 152, line 111: `jl .main_Column`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x55555555e509 <main.main_Column+55>:    jl     0x55555555e4d2 <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x0                0                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4d2     <main.main_Column>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Column`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555e509` and is now `0x55555555e4d2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 152, line 98: `mov r12d, ebx`

*red is the lowest byte*

```text
(gdb) x/i $rip
=> 0x55555555e4d2 <main.main_Column>:    mov    r12d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120       * r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x0                0                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4d5     <main.main_Column+3>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r12d`. The number is `1`. Before, `r12d` held `0xff000000`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xff000000` and is now `0x1`. `rip` was `0x55555555e4d2` and is now `0x55555555e4d5`. The instruction is 3 bytes long (`41 89 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 152, line 99: `call Draw_Band`

*band 0*

```text
(gdb) x/i $rip
=> 0x55555555e4d5 <main.main_Column+3>:    call   0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x0                0                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e460     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4da    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555e4da`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe800` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e4d5` and is now `0x55555555e460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7f8`, holds `da e4 55 55 55 55 00 00`. As a number that is `0x55555555e4da`.

#### Step 82 of 152, line 55: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x0                0                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e464     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f8`. The processor calculates 0x7fffffffe7f8 − 8 = 0x7fffffffe7f0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe7f0`. `rip` was `0x55555555e460` and is now `0x55555555e464`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 83 of 152, line 56: `lea edi, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e464 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    edi,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x0                0                      fs     0x0                0
* rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e468     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `1` and `rbx` holds `1`. The result 66 (in hex `0x42`) goes into `edi`.
- **Registers:**  `rdi` was `0x555555651468` and is now `0x42`. `rip` was `0x55555555e464` and is now `0x55555555e468`. The instruction is 4 bytes long (`8d 7c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 152, line 57: `imul esi, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e468 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   esi,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
* rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46c     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 0 × 80 = 0. The result goes into `esi`.
- **Registers:**  `rsi` was `0x555557d8e440` and is now `0x0`. `rip` was `0x55555555e468` and is now `0x55555555e46c`. The instruction is 4 bytes long (`41 6b f5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 152, line 58: `add esi, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x55555555e46c <Draw_Band.Draw_Band_Push_Registers+12>:    add    esi,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
* rsi 0x2d               45                     r13 0x0                0                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `esi` held `0`. The processor calculates 0 + 45 = 45 and puts the result into `esi`.
- **Registers:**  `rsi` was `0x0` and is now `0x2d`. `rip` was `0x55555555e46c` and is now `0x55555555e46f`. The instruction is 3 bytes long (`83 c6 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 152, line 59: `mov edx, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e46f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    edx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x2                2                      r12 0x1                1                      es     0x0                0
  rsi 0x2d               45                     r13 0x0                0                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e474     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `edx`. That fills 4 bytes. Before, `edx` held `0x57d8e440`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555557d8e440` and is now `0x2`. `rip` was `0x55555555e46f` and is now `0x55555555e474`. The instruction is 5 bytes long (`ba 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 152, line 60: `mov ecx, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e474 <Draw_Band.Draw_Band_Push_Registers+20>:    mov    ecx,0x46
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0x1                1                      es     0x0                0
  rsi 0x2d               45                     r13 0x0                0                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e479     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x46`. `rip` was `0x55555555e474` and is now `0x55555555e479`. The instruction is 5 bytes long (`b9 46 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 152, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x55555555e479 <Draw_Band.Draw_Band_Push_Registers+25>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                    * r12 0xff000001         4278190081             es     0x0                0
  rsi 0x2d               45                     r13 0x0                0                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e480     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0001 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0000 0000 0000 0000 0001 result = -16777215`
- **Registers:**  `r12` was `0x1` and is now `0xff000001`. `rip` was `0x55555555e479` and is now `0x55555555e480`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 152, line 62: `mov r8d, r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e480 <Draw_Band.Draw_Band_Push_Registers+32>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0xff000001         4278190081             es     0x0                0
  rsi 0x2d               45                     r13 0x0                0                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e483     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0xff000001         4278190081             eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `0xff000001` (with a sign that is -16777215). Before, `r8d` held `0x57defd00`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x555557defd00` and is now `0xff000001`. `rip` was `0x55555555e480` and is now `0x55555555e483`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 152, line 63: `call DrawRectangle wrt ..plt`

*draw the column*

```text
(gdb) x/i $rip
=> 0x55555555e483 <Draw_Band.Draw_Band_Push_Registers+35>:    call   0x5555555a0370 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0xff000001         4278190081             es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x0                0                      fs     0x0                0
* rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e488     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x46` and is now `0x0`. `rdx` was `0x2` and is now `0x555557d8e440`. `rsi` was `0x2d` and is now `0x555557d8e440`. `rdi` was `0x42` and is now `0x555555651468`. `r8` was `0xff000001` and is now `0x555557defd00`. `rip` was `0x55555555e483` and is now `0x55555555e488`. The instruction is 5 bytes long (`e8 e8 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 152, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x55555555e488 <Draw_Band.Draw_Band_Push_Registers+40>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000001         4278190081             es     0x0                0
  rsi 0x555557d8e440     93825034413120       * r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e48b     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x55555555e488` and is now `0x55555555e48b`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 152, line 66: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e48b <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000001         4278190081             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e48f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4da    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f0`. The processor calculates 0x7fffffffe7f0 + 8 = 0x7fffffffe7f8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7f0` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e48b` and is now `0x55555555e48f`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 93 of 152, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555e48f <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000001         4278190081             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4da     <main.main_Column+8>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555e4da`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe800`. `rip` was `0x55555555e48f` and is now `0x55555555e4da`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7f8`. There stood `da e4 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 94 of 152, line 100: `mov r12d, ebx`

*load the brightness*

```text
(gdb) x/i $rip
=> 0x55555555e4da <main.main_Column+8>:    mov    r12d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120       * r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4dd     <main.main_Column+1…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r12d`. The number is `1`. Before, `r12d` held `0xff000001`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xff000001` and is now `0x1`. `rip` was `0x55555555e4da` and is now `0x55555555e4dd`. The instruction is 3 bytes long (`41 89 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 152, line 101: `shl r12d, 8`

*green is byte 1*

```text
(gdb) x/i $rip
=> 0x55555555e4dd <main.main_Column+11>:    shl    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120       * r12 0x100              256                    es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4e1     <main.main_Column+1…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It moves all bits of `r12d` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0001 before = 10000 0000 0000 0000 0000 0001 0000 0000 after = 256`
- **Registers:**  `r12` was `0x1` and is now `0x100`. `rip` was `0x55555555e4dd` and is now `0x55555555e4e1`. The instruction is 4 bytes long (`41 c1 e4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 152, line 102: `call Draw_Band`

*band 1*

```text
(gdb) x/i $rip
=> 0x55555555e4e1 <main.main_Column+15>:    call   0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x100              256                    es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e460     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4e6    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555e4e6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe800` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e4e1` and is now `0x55555555e460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7f8`, holds `e6 e4 55 55 55 55 00 00`. As a number that is `0x55555555e4e6`.

#### Step 97 of 152, line 55: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x100              256                    es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e464     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f8`. The processor calculates 0x7fffffffe7f8 − 8 = 0x7fffffffe7f0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe7f0`. `rip` was `0x55555555e460` and is now `0x55555555e464`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 98 of 152, line 56: `lea edi, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e464 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    edi,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x100              256                    es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e468     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `1` and `rbx` holds `1`. The result 66 (in hex `0x42`) goes into `edi`.
- **Registers:**  `rdi` was `0x555555651468` and is now `0x42`. `rip` was `0x55555555e464` and is now `0x55555555e468`. The instruction is 4 bytes long (`8d 7c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 152, line 57: `imul esi, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e468 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   esi,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x100              256                    es     0x0                0
* rsi 0x50               80                     r13 0x1                1                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46c     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 1 × 80 = 80. The result goes into `esi`.
- **Registers:**  `rsi` was `0x555557d8e440` and is now `0x50`. `rip` was `0x55555555e468` and is now `0x55555555e46c`. The instruction is 4 bytes long (`41 6b f5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 152, line 58: `add esi, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x55555555e46c <Draw_Band.Draw_Band_Push_Registers+12>:    add    esi,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x100              256                    es     0x0                0
* rsi 0x7d               125                    r13 0x1                1                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `esi` held 80 (in hex `0x50`). The processor calculates 80 + 45 = 125 and puts the result into `esi`.
- **Registers:**  `rsi` was `0x50` and is now `0x7d`. `rip` was `0x55555555e46c` and is now `0x55555555e46f`. The instruction is 3 bytes long (`83 c6 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 152, line 59: `mov edx, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e46f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    edx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x2                2                      r12 0x100              256                    es     0x0                0
  rsi 0x7d               125                    r13 0x1                1                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e474     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `edx`. That fills 4 bytes. Before, `edx` held `0x57d8e440`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555557d8e440` and is now `0x2`. `rip` was `0x55555555e46f` and is now `0x55555555e474`. The instruction is 5 bytes long (`ba 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 152, line 60: `mov ecx, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e474 <Draw_Band.Draw_Band_Push_Registers+20>:    mov    ecx,0x46
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0x100              256                    es     0x0                0
  rsi 0x7d               125                    r13 0x1                1                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e479     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x46`. `rip` was `0x55555555e474` and is now `0x55555555e479`. The instruction is 5 bytes long (`b9 46 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 152, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x55555555e479 <Draw_Band.Draw_Band_Push_Registers+25>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                    * r12 0xff000100         4278190336             es     0x0                0
  rsi 0x7d               125                    r13 0x1                1                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e480     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0001 0000 0000 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0000 0000 0001 0000 0000 result = -16776960`
- **Registers:**  `r12` was `0x100` and is now `0xff000100`. `rip` was `0x55555555e479` and is now `0x55555555e480`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 152, line 62: `mov r8d, r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e480 <Draw_Band.Draw_Band_Push_Registers+32>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0xff000100         4278190336             es     0x0                0
  rsi 0x7d               125                    r13 0x1                1                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e483     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0xff000100         4278190336             eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `0xff000100` (with a sign that is -16776960). Before, `r8d` held `0x57defd00`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x555557defd00` and is now `0xff000100`. `rip` was `0x55555555e480` and is now `0x55555555e483`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 152, line 63: `call DrawRectangle wrt ..plt`

*draw the column*

```text
(gdb) x/i $rip
=> 0x55555555e483 <Draw_Band.Draw_Band_Push_Registers+35>:    call   0x5555555a0370 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0xff000100         4278190336             es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e488     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x46` and is now `0x0`. `rdx` was `0x2` and is now `0x555557d8e440`. `rsi` was `0x7d` and is now `0x555557d8e440`. `rdi` was `0x42` and is now `0x555555651468`. `r8` was `0xff000100` and is now `0x555557defd00`. `rip` was `0x55555555e483` and is now `0x55555555e488`. The instruction is 5 bytes long (`e8 e8 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 106 of 152, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x55555555e488 <Draw_Band.Draw_Band_Push_Registers+40>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000100         4278190336             es     0x0                0
  rsi 0x555557d8e440     93825034413120       * r13 0x2                2                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e48b     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4e6
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r13` was `0x1` and is now `0x2`. `rip` was `0x55555555e488` and is now `0x55555555e48b`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 152, line 66: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e48b <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000100         4278190336             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e48f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4e6    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f0`. The processor calculates 0x7fffffffe7f0 + 8 = 0x7fffffffe7f8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7f0` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e48b` and is now `0x55555555e48f`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 108 of 152, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555e48f <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff000100         4278190336             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4e6     <main.main_Column+2…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555e4e6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe800`. `rip` was `0x55555555e48f` and is now `0x55555555e4e6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7f8`. There stood `e6 e4 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 109 of 152, line 103: `mov r12d, ebx`

*load the brightness*

```text
(gdb) x/i $rip
=> 0x55555555e4e6 <main.main_Column+20>:    mov    r12d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120       * r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4e9     <main.main_Column+2…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r12d`. The number is `1`. Before, `r12d` held `0xff000100`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xff000100` and is now `0x1`. `rip` was `0x55555555e4e6` and is now `0x55555555e4e9`. The instruction is 3 bytes long (`41 89 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 152, line 104: `shl r12d, 16`

*blue is byte 2*

```text
(gdb) x/i $rip
=> 0x55555555e4e9 <main.main_Column+23>:    shl    r12d,0x10
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120       * r12 0x10000            65536                  es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4ed     <main.main_Column+2…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It moves all bits of `r12d` 16 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0001 before = 10000 0000 0000 0001 0000 0000 0000 0000 after = 65536`
- **Registers:**  `r12` was `0x1` and is now `0x10000`. `rip` was `0x55555555e4e9` and is now `0x55555555e4ed`. The instruction is 4 bytes long (`41 c1 e4 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 152, line 105: `call Draw_Band`

*band 2*

```text
(gdb) x/i $rip
=> 0x55555555e4ed <main.main_Column+27>:    call   0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x10000            65536                  es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e460     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4f2    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555e4f2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe800` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e4ed` and is now `0x55555555e460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7f8`, holds `f2 e4 55 55 55 55 00 00`. As a number that is `0x55555555e4f2`.

#### Step 112 of 152, line 55: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x10000            65536                  es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e464     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f8`. The processor calculates 0x7fffffffe7f8 − 8 = 0x7fffffffe7f0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe7f0`. `rip` was `0x55555555e460` and is now `0x55555555e464`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 113 of 152, line 56: `lea edi, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e464 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    edi,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x10000            65536                  es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
* rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e468     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `1` and `rbx` holds `1`. The result 66 (in hex `0x42`) goes into `edi`.
- **Registers:**  `rdi` was `0x555555651468` and is now `0x42`. `rip` was `0x55555555e464` and is now `0x55555555e468`. The instruction is 4 bytes long (`8d 7c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 152, line 57: `imul esi, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e468 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   esi,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x10000            65536                  es     0x0                0
* rsi 0xa0               160                    r13 0x2                2                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46c     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 2 × 80 = 160. The result goes into `esi`.
- **Registers:**  `rsi` was `0x555557d8e440` and is now `0xa0`. `rip` was `0x55555555e468` and is now `0x55555555e46c`. The instruction is 4 bytes long (`41 6b f5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 152, line 58: `add esi, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x55555555e46c <Draw_Band.Draw_Band_Push_Registers+12>:    add    esi,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x10000            65536                  es     0x0                0
* rsi 0xcd               205                    r13 0x2                2                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `esi` held 160 (in hex `0xa0`). The processor calculates 160 + 45 = 205 and puts the result into `esi`.
- **Registers:**  `rsi` was `0xa0` and is now `0xcd`. `rip` was `0x55555555e46c` and is now `0x55555555e46f`. The instruction is 3 bytes long (`83 c6 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 152, line 59: `mov edx, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e46f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    edx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x2                2                      r12 0x10000            65536                  es     0x0                0
  rsi 0xcd               205                    r13 0x2                2                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e474     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `edx`. That fills 4 bytes. Before, `edx` held `0x57d8e440`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555557d8e440` and is now `0x2`. `rip` was `0x55555555e46f` and is now `0x55555555e474`. The instruction is 5 bytes long (`ba 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 152, line 60: `mov ecx, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e474 <Draw_Band.Draw_Band_Push_Registers+20>:    mov    ecx,0x46
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0x10000            65536                  es     0x0                0
  rsi 0xcd               205                    r13 0x2                2                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e479     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x46`. `rip` was `0x55555555e474` and is now `0x55555555e479`. The instruction is 5 bytes long (`b9 46 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 152, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x55555555e479 <Draw_Band.Draw_Band_Push_Registers+25>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                    * r12 0xff010000         4278255616             es     0x0                0
  rsi 0xcd               205                    r13 0x2                2                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e480     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0001 0000 0000 0000 0000 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0001 0000 0000 0000 0000 result = -16711680`
- **Registers:**  `r12` was `0x10000` and is now `0xff010000`. `rip` was `0x55555555e479` and is now `0x55555555e480`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 152, line 62: `mov r8d, r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e480 <Draw_Band.Draw_Band_Push_Registers+32>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0xff010000         4278255616             es     0x0                0
  rsi 0xcd               205                    r13 0x2                2                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e483     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0xff010000         4278255616             eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `0xff010000` (with a sign that is -16711680). Before, `r8d` held `0x57defd00`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x555557defd00` and is now `0xff010000`. `rip` was `0x55555555e480` and is now `0x55555555e483`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 152, line 63: `call DrawRectangle wrt ..plt`

*draw the column*

```text
(gdb) x/i $rip
=> 0x55555555e483 <Draw_Band.Draw_Band_Push_Registers+35>:    call   0x5555555a0370 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0xff010000         4278255616             es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x2                2                      fs     0x0                0
* rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e488     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x46` and is now `0x0`. `rdx` was `0x2` and is now `0x555557d8e440`. `rsi` was `0xcd` and is now `0x555557d8e440`. `rdi` was `0x42` and is now `0x555555651468`. `r8` was `0xff010000` and is now `0x555557defd00`. `rip` was `0x55555555e483` and is now `0x55555555e488`. The instruction is 5 bytes long (`e8 e8 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 121 of 152, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x55555555e488 <Draw_Band.Draw_Band_Push_Registers+40>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff010000         4278255616             es     0x0                0
  rsi 0x555557d8e440     93825034413120       * r13 0x3                3                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e48b     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4f2
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r13` was `0x2` and is now `0x3`. `rip` was `0x55555555e488` and is now `0x55555555e48b`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 152, line 66: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e48b <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff010000         4278255616             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x3                3                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e48f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4f2    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f0`. The processor calculates 0x7fffffffe7f0 + 8 = 0x7fffffffe7f8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7f0` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e48b` and is now `0x55555555e48f`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 123 of 152, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555e48f <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff010000         4278255616             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x3                3                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4f2     <main.main_Column+3…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555e4f2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe800`. `rip` was `0x55555555e48f` and is now `0x55555555e4f2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7f8`. There stood `f2 e4 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 124 of 152, line 106: `imul r12d, ebx, 0x010101`

*the same in all three bytes*

```text
(gdb) x/i $rip
=> 0x55555555e4f2 <main.main_Column+32>:    imul   r12d,ebx,0x10101
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120       * r12 0x10101            65793                  es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x3                3                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4f9     <main.main_Column+3…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 1 × 65793 = 65793. The result goes into `r12d`.
- **Registers:**  `r12` was `0xff010000` and is now `0x10101`. `rip` was `0x55555555e4f2` and is now `0x55555555e4f9`. The instruction is 7 bytes long (`44 69 e3 01 01 01 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 152, line 107: `call Draw_Band`

*band 3*

```text
(gdb) x/i $rip
=> 0x55555555e4f9 <main.main_Column+39>:    call   0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x10101            65793                  es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x3                3                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e460     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4fe    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555e4fe`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe800` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e4f9` and is now `0x55555555e460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7f8`, holds `fe e4 55 55 55 55 00 00`. As a number that is `0x55555555e4fe`.

#### Step 126 of 152, line 55: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x10101            65793                  es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x3                3                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e464     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f8`. The processor calculates 0x7fffffffe7f8 − 8 = 0x7fffffffe7f0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe7f0`. `rip` was `0x55555555e460` and is now `0x55555555e464`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 127 of 152, line 56: `lea edi, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e464 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    edi,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x10101            65793                  es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x3                3                      fs     0x0                0
* rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e468     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `1` and `rbx` holds `1`. The result 66 (in hex `0x42`) goes into `edi`.
- **Registers:**  `rdi` was `0x555555651468` and is now `0x42`. `rip` was `0x55555555e464` and is now `0x55555555e468`. The instruction is 4 bytes long (`8d 7c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 152, line 57: `imul esi, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e468 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   esi,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x10101            65793                  es     0x0                0
* rsi 0xf0               240                    r13 0x3                3                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46c     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 3 × 80 = 240. The result goes into `esi`.
- **Registers:**  `rsi` was `0x555557d8e440` and is now `0xf0`. `rip` was `0x55555555e468` and is now `0x55555555e46c`. The instruction is 4 bytes long (`41 6b f5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 152, line 58: `add esi, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x55555555e46c <Draw_Band.Draw_Band_Push_Registers+12>:    add    esi,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x10101            65793                  es     0x0                0
* rsi 0x11d              285                    r13 0x3                3                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `esi` held 240 (in hex `0xf0`). The processor calculates 240 + 45 = 285 and puts the result into `esi`.
- **Registers:**  `rsi` was `0xf0` and is now `0x11d`. `rip` was `0x55555555e46c` and is now `0x55555555e46f`. The instruction is 3 bytes long (`83 c6 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 152, line 59: `mov edx, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e46f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    edx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x2                2                      r12 0x10101            65793                  es     0x0                0
  rsi 0x11d              285                    r13 0x3                3                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e474     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `edx`. That fills 4 bytes. Before, `edx` held `0x57d8e440`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555557d8e440` and is now `0x2`. `rip` was `0x55555555e46f` and is now `0x55555555e474`. The instruction is 5 bytes long (`ba 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 131 of 152, line 60: `mov ecx, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e474 <Draw_Band.Draw_Band_Push_Registers+20>:    mov    ecx,0x46
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0x10101            65793                  es     0x0                0
  rsi 0x11d              285                    r13 0x3                3                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e479     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x46`. `rip` was `0x55555555e474` and is now `0x55555555e479`. The instruction is 5 bytes long (`b9 46 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 152, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x55555555e479 <Draw_Band.Draw_Band_Push_Registers+25>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                    * r12 0xff010101         4278255873             es     0x0                0
  rsi 0x11d              285                    r13 0x3                3                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e480     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0001 0000 0001 0000 0001 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0001 0000 0001 0000 0001 result = -16711423`
- **Registers:**  `r12` was `0x10101` and is now `0xff010101`. `rip` was `0x55555555e479` and is now `0x55555555e480`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 152, line 62: `mov r8d, r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e480 <Draw_Band.Draw_Band_Push_Registers+32>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0xff010101         4278255873             es     0x0                0
  rsi 0x11d              285                    r13 0x3                3                      fs     0x0                0
  rdi 0x42               66                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e483     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0xff010101         4278255873             eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `0xff010101` (with a sign that is -16711423). Before, `r8d` held `0x57defd00`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x555557defd00` and is now `0xff010101`. `rip` was `0x55555555e480` and is now `0x55555555e483`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 152, line 63: `call DrawRectangle wrt ..plt`

*draw the column*

```text
(gdb) x/i $rip
=> 0x55555555e483 <Draw_Band.Draw_Band_Push_Registers+35>:    call   0x5555555a0370 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0xff010101         4278255873             es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x3                3                      fs     0x0                0
* rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e488     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x46` and is now `0x0`. `rdx` was `0x2` and is now `0x555557d8e440`. `rsi` was `0x11d` and is now `0x555557d8e440`. `rdi` was `0x42` and is now `0x555555651468`. `r8` was `0xff010101` and is now `0x555557defd00`. `rip` was `0x55555555e483` and is now `0x55555555e488`. The instruction is 5 bytes long (`e8 e8 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 135 of 152, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x55555555e488 <Draw_Band.Draw_Band_Push_Registers+40>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff010101         4278255873             es     0x0                0
  rsi 0x555557d8e440     93825034413120       * r13 0x4                4                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e48b     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4fe
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r13` was `0x3` and is now `0x4`. `rip` was `0x55555555e488` and is now `0x55555555e48b`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 152, line 66: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e48b <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff010101         4278255873             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x4                4                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e48f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4fe    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f0`. The processor calculates 0x7fffffffe7f0 + 8 = 0x7fffffffe7f8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7f0` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e48b` and is now `0x55555555e48f`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 137 of 152, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555e48f <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff010101         4278255873             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x4                4                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4fe     <main.main_Column+4…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555e4fe`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe800`. `rip` was `0x55555555e48f` and is now `0x55555555e4fe`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7f8`. There stood `fe e4 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 138 of 152, line 108: `xor r13d, r13d`

*back to the first band*

```text
(gdb) x/i $rip
=> 0x55555555e4fe <main.main_Column+44>:    xor    r13d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff010101         4278255873             es     0x0                0
  rsi 0x555557d8e440     93825034413120       * r13 0x0                0                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e501     <main.main_Column+4…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r13d`. Before, it held `4`.
- **Registers:**  `r13` was `0x4` and is now `0x0`. `rip` was `0x55555555e4fe` and is now `0x55555555e501`. The instruction is 3 bytes long (`45 31 ed`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 152, line 109: `inc ebx`

*a little brighter*

```text
(gdb) x/i $rip
=> 0x55555555e501 <main.main_Column+47>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x2                2                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff010101         4278255873             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x0                0                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e503     <main.main_Column+4…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x55555555e501` and is now `0x55555555e503`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 140 of 152, line 110: `cmp ebx, 256`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x55555555e503 <main.main_Column+49>:    cmp    ebx,0x100
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff010101         4278255873             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x0                0                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e509     <main.main_Column+5…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number 256 (in hex `0x100`). Secretly it subtracts: 2 − 256 = -254. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e503` and is now `0x55555555e509`. The instruction is 6 bytes long (`81 fb 00 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 152, line 111: `jl .main_Column`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x55555555e509 <main.main_Column+55>:    jl     0x55555555e4d2 <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0xff010101         4278255873             es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x0                0                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4d2     <main.main_Column>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Column`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555e509` and is now `0x55555555e4d2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main+123
(gdb) continue
```

#### Step 142 of 152, line 112: `call EndDrawing wrt ..plt`

*show the picture*

```text
(gdb) x/i $rip
=> 0x55555555e50b <main.main_Column+57>:    call   0x55555555e59b <EndDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x100              256                  * r10 0x0                0                      ss     0x2b               43
* rcx 0x17331            95025                * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0xffffffff         4294967295             es     0x0                0
* rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
* rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e510     <main.main_Column+6…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `EndDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x0` and is now `0x17331`. `rdx` was `0x555557d8e440` and is now `0x1`. `rsi` was `0x555557d8e440` and is now `0x0`. `rdi` was `0x555555651468` and is now `0x555555724de0`. `r8` was `0x555557defd00` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe630` and is now `0x0`. `r11` was `0x1` and is now `0x7ffff7d00740`. `rip` was `0x55555555e50b` and is now `0x55555555e510`. The instruction is 5 bytes long (`e8 8b 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 143 of 152, line 113: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x55555555e510 <main.main_Column+62>:    jmp    0x55555555e4b8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x100              256                    r10 0x0                0                      ss     0x2b               43
  rcx 0x17331            95025                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0xffffffff         4294967295             es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4b8     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555e510` and is now `0x55555555e4b8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 152, line 90: `call WindowShouldClose wrt ..plt`

*should the window close?*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 1` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x55555555e4b8 <main.main_Next>:    call   0x55555555e587 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x100              256                  * r10 0x2                2                      ss     0x2b               43
  rcx 0x17331            95025                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0xffffffff         4294967295             es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4bd     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x2`. `rip` was `0x55555555e4b8` and is now `0x55555555e4bd`. The instruction is 5 bytes long (`e8 ca 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 145 of 152, line 91: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e4bd <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x100              256                    r10 0x2                2                      ss     0x2b               43
  rcx 0x17331            95025                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0xffffffff         4294967295             es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4bf     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `test` looks at `al`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e4bd` and is now `0x55555555e4bf`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 152, line 92: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x55555555e4bf <main.main_Next+7>:    jne    0x55555555e512 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x100              256                    r10 0x2                2                      ss     0x2b               43
  rcx 0x17331            95025                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0xffffffff         4294967295             es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e512     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555e4bf` and is now `0x55555555e512`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 152, line 115: `call CloseWindow wrt ..plt`

*close the window*

```text
(gdb) x/i $rip
=> 0x55555555e512 <main.main_Close>:    call   0x55555557f950 <CloseWindow>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555e517
(gdb) continue
[LWP 95047 exited]
[LWP 95046 exited]
[LWP 95045 exited]
[LWP 95044 exited]
[LWP 95039 exited]
[LWP 95042 exited]
[LWP 95043 exited]
[LWP 95041 exited]
[LWP 95048 exited]
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x100              256                  * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555674020     93824993411104         r12 0xffffffff         4294967295             es     0x0                0
* rsi 0x555555602922     93824992946466         r13 0x0                0                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e517     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `CloseWindow wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x17331` and is now `0x2`. `rdx` was `0x1` and is now `0x555555674020`. `rsi` was `0x0` and is now `0x555555602922`. `rdi` was `0x555555724de0` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `rip` was `0x55555555e512` and is now `0x55555555e517`. The instruction is 5 bytes long (`e8 39 14 02 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 148 of 152, line 117: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555e517 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x100              256                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674020     93824993411104         r12 0xffffffff         4294967295             es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x0                0                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e519     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555e517` and is now `0x55555555e519`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 149 of 152, line 118: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555e519 <main.main_Pop_Registers+2>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x100              256                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674020     93824993411104         r12 0xffffffff         4294967295             es     0x0                0
  rsi 0x555555602922     93824992946466       * r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe808     0x7fffffffe808       * rip    0x55555555e51b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
0x7fffffffe838:    0x000055555555e490    0x00007fffffffe870
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe800` becomes `0x7fffffffe808`.
- **Registers:**  `rsp` was `0x7fffffffe800` and is now `0x7fffffffe808`. `r13` was `0x0` and is now `0x1`. `rip` was `0x55555555e519` and is now `0x55555555e51b`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe800`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 150 of 152, line 119: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555e51b <main.main_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x100              256                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674020     93824993411104       * r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x55555555e51d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
0x7fffffffe840:    0x00007fffffffe870    0x00007ffff7ab3eff
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe948`. Then `rsp` becomes 8 larger: `0x7fffffffe808` becomes `0x7fffffffe810`.
- **Registers:**  `rsp` was `0x7fffffffe808` and is now `0x7fffffffe810`. `r12` was `0xffffffff` and is now `0x7fffffffe948`. `rip` was `0x55555555e51b` and is now `0x55555555e51d`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe808`. There stood `48 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `board.asm`: the source code

```nasm
;
; FILE: board.asm
;
; DESCRIPTION:
; Draws a chessboard with two loops.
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
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
WHITE                         equ 0xFFEEF0EB                    ; nearly white
GRAY                          equ 0xFF5A5446                    ; dark gray

SIZE                          equ 44                            ; pixels of one field

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Board", 0                                          ; title of the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws 64 fields.
;
; @details A field is bright if row plus column is even.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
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
  xor       ebx, ebx                                            ; begin with row 0
.main_Row:
  xor       r12d, r12d                                          ; begin with column 0
.main_Column:
  mov       eax, GRAY                                           ; expect a dark field
  lea       r10d, [rbx+r12]                                     ; row plus column
  test      r10d, 1                                             ; is it odd?
  jnz       .main_Draw                                          ; yes, it is dark
  mov       eax, WHITE                                          ; no, it is bright
.main_Draw:
  mov       r8d, eax                                            ; load the color
  imul      edi, r12d, SIZE                                     ; column in pixels
  add       edi, 144                                            ; the board begins here
  imul      esi, ebx, SIZE                                      ; row in pixels
  add       esi, 24                                             ; the board begins here
  mov       edx, SIZE                                           ; load the width
  mov       ecx, SIZE                                           ; load the height
  call      DrawRectangle wrt ..plt                             ; draw one field
  inc       r12d                                                ; go to the next column
  cmp       r12d, 8                                             ; compare with the count
  jl        .main_Column                                        ; repeat for the whole row
  inc       ebx                                                 ; go to the next row
  cmp       ebx, 8                                              ; compare with the count
  jl        .main_Row                                           ; repeat for all rows
  call      EndDrawing wrt ..plt                                ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow wrt ..plt                               ; close the window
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
| 14       | `extern BeginDrawing`                                     | `BeginDrawing` is not in this file. The linker finds it in a library. |
| 15       | `extern ClearBackground`                                  | `ClearBackground` is not in this file. The linker finds it in a library. |
| 16       | `extern CloseWindow`                                      | `CloseWindow` is not in this file. The linker finds it in a library. |
| 17       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 18       | `extern EndDrawing`                                       | `EndDrawing` is not in this file. The linker finds it in a library. |
| 19       | `extern InitWindow`                                       | `InitWindow` is not in this file. The linker finds it in a library. |
| 20       | `extern SetTargetFPS`                                     | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 21       | `extern WindowShouldClose`                                | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 23       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `WIDTH equ 640`                                           | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `HEIGHT equ 400`                                          | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `NIGHT equ 0xFF0E0C08`                                    | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `WHITE equ 0xFFEEF0EB`                                    | It gives a number a name: `WHITE` means `0xFFEEF0EB` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `GRAY equ 0xFF5A5446`                                     | It gives a number a name: `GRAY` means `0xFF5A5446` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 31       | `SIZE equ 44`                                             | It gives a number a name: `SIZE` means `44` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 37       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 38       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 39       | `db "Board", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 45       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `main:`                                                   | The function `main` begins here. What it does: Draws 64 fields. |
| 56       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 57       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 59       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 60       | `mov edi, WIDTH`                                          | It puts the number `WIDTH` (that is 640) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 61       | `mov esi, HEIGHT`                                         | It puts the number `HEIGHT` (that is 400) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 62       | `lea rdx, [Title]`                                        | It works out the address of `Title` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `call InitWindow wrt ..plt`                               | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. The words `wrt ..plt` let the linker find it in a library. |
| 64       | `mov edi, 60`                                             | It puts the number 60 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 65       | `call SetTargetFPS wrt ..plt`                             | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. The words `wrt ..plt` let the linker find it in a library. |
| 66       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 67       | `call WindowShouldClose wrt ..plt`                        | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 69       | `jnz .main_Close`                                         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 70       | `call BeginDrawing wrt ..plt`                             | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. The words `wrt ..plt` let the linker find it in a library. |
| 71       | `mov edi, NIGHT`                                          | It puts the number `NIGHT` (that is 0xFF0E0C08) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 72       | `call ClearBackground wrt ..plt`                          | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. The words `wrt ..plt` let the linker find it in a library. |
| 73       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 74       | `.main_Row:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Row`. |
| 75       | `xor r12d, r12d`                                          | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 76       | `.main_Column:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Column`. |
| 77       | `mov eax, GRAY`                                           | It puts the number `GRAY` (that is 0xFF5A5446) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 78       | `lea r10d, [rbx+r12]`                                     | It works out the address in `rbx` plus `r12` and puts this address into `r10d`. It only calculates: it does not read the memory. No flag changes. |
| 79       | `test r10d, 1`                                            | It looks at the bits of `r10d` where the number 1 has a 1, and changes nothing but the flags. ZF becomes 1 if all of these bits are 0. |
| 80       | `jnz .main_Draw`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Draw`. If no, it simply goes on with the next line. |
| 81       | `mov eax, WHITE`                                          | It puts the number `WHITE` (that is 0xFFEEF0EB) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 82       | `.main_Draw:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Draw`. |
| 83       | `mov r8d, eax`                                            | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 84       | `imul edi, r12d, SIZE`                                    | It multiplies the number in `r12d` by the number `SIZE` (that is 44) and puts the product into `edi`. Writing to `edi` sets the upper half of `rdi` to 0. CF and OF become 1 if the product does not fit. |
| 85       | `add edi, 144`                                            | It adds the number 144 to `edi` (4 bytes). The sum stays in `edi`. Writing to `edi` sets the upper half of `rdi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 86       | `imul esi, ebx, SIZE`                                     | It multiplies the number in `ebx` by the number `SIZE` (that is 44) and puts the product into `esi`. Writing to `esi` sets the upper half of `rsi` to 0. CF and OF become 1 if the product does not fit. |
| 87       | `add esi, 24`                                             | It adds the number 24 to `esi` (4 bytes). The sum stays in `esi`. Writing to `esi` sets the upper half of `rsi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 88       | `mov edx, SIZE`                                           | It puts the number `SIZE` (that is 44) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 89       | `mov ecx, SIZE`                                           | It puts the number `SIZE` (that is 44) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 90       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 91       | `inc r12d`                                                | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 92       | `cmp r12d, 8`                                             | It compares the number in `r12d` (4 bytes) with the number 8. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 93       | `jl .main_Column`                                         | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Column`. If no, it simply goes on with the next line. |
| 94       | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 95       | `cmp ebx, 8`                                              | It compares the number in `ebx` (4 bytes) with the number 8. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 96       | `jl .main_Row`                                            | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Row`. If no, it simply goes on with the next line. |
| 97       | `call EndDrawing wrt ..plt`                               | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. The words `wrt ..plt` let the linker find it in a library. |
| 98       | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 99       | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 100      | `call CloseWindow wrt ..plt`                              | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. The words `wrt ..plt` let the linker find it in a library. |
| 101      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 102      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 103      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 104      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 105      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 106      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 112      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `board` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK067
$ nasm -f elf64 board.asm
$ gcc board.o -o board -L../lib -lraylib -lGL -lX11 -lm
$ gdb -q ./board
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555e460 in main ()
(gdb) x/i $rip
=> 0x55555555e460 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 67 board
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 283, line 57: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x55555555e461     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe848` becomes `0x7fffffffe840`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe848` and is now `0x7fffffffe840`. `rip` was `0x55555555e460` and is now `0x55555555e461`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe840`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 283, line 58: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555e461 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe838     0x7fffffffe838       * rip    0x55555555e463     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe858:    0x00007fffffffe978    0x00000001ffffe988
0x7fffffffe868:    0x000055555555e460    0x00007fffffffe8a0
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe840` becomes `0x7fffffffe838`. Then the number `0x7fffffffe978` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe840` and is now `0x7fffffffe838`. `rip` was `0x55555555e461` and is now `0x55555555e463`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe838`, holds `78 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe978`.

#### Step 3 of 283, line 59: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e463 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e467     <main+7>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `rsp` held `0x7fffffffe838`. The processor calculates 0x7fffffffe838 − 8 = 0x7fffffffe830 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe838` and is now `0x7fffffffe830`. `rip` was `0x55555555e463` and is now `0x55555555e467`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 283, line 60: `mov edi, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e467 <main+7>:    mov    edi,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
* rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e46c     <main+12>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 640 (in hex `0x280`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x280`. `rip` was `0x55555555e467` and is now `0x55555555e46c`. The instruction is 5 bytes long (`bf 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 283, line 61: `mov esi, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e46c <main+12>:    mov    esi,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e471     <main+17>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 400 (in hex `0x190`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe978` (with a sign that is -5768). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe978` and is now `0x190`. `rip` was `0x55555555e46c` and is now `0x55555555e471`. The instruction is 5 bytes long (`be 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 283, line 62: `lea rdx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x55555555e471 <main+17>:    lea    rdx,[rip+0xe7b98]        # 0x555555646010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
* rdx 0x555555646010     93824993222672         r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e478     <main+24>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646010` goes into `rdx`. This is the address of `Title`.
- **Registers:**  `rdx` was `0x7fffffffe988` and is now `0x555555646010`. `rip` was `0x55555555e471` and is now `0x55555555e478`. The instruction is 7 bytes long (`48 8d 15 98 7b 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 283, line 63: `call InitWindow wrt ..plt`

*open the window*

```text
(gdb) x/i $rip
=> 0x55555555e478 <main+24>:    call   0x55555555e510 <InitWindow>
(gdb) nexti
[New LWP 95061]
[New LWP 95062]
[New LWP 95063]
[New LWP 95064]
[New LWP 95065]
[New LWP 95066]
[New LWP 95067]
[New LWP 95068]
[New LWP 95069]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x78dde6e5fd29f055 8709371129873690709    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e47d     <main+29>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `InitWindow wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x555555645098` and is now `0xe3830d20`. `rdx` was `0x555555646010` and is now `0x71c18690`. `rsi` was `0x190` and is now `0xbeeb8da01859f727`. `rdi` was `0x280` and is now `0x78dde6e5fd29f055`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x55555555e478` and is now `0x55555555e47d`. The instruction is 5 bytes long (`e8 93 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 283, line 64: `mov edi, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x55555555e47d <main+29>:    mov    edi,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e482     <main+34>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `edi`. That fills 4 bytes. Before, `edi` held `0xfd29f055`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x55555555e47d` and is now `0x55555555e482`. The instruction is 5 bytes long (`bf 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 283, line 65: `call SetTargetFPS wrt ..plt`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x55555555e482 <main+34>:    call   0x55555555e63a <SetTargetFPS>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555e487
(gdb) continue
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e487     <main.main_Next>    gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `SetTargetFPS wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x55555555e482` and is now `0x55555555e487`. The instruction is 5 bytes long (`e8 b3 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 283, line 67: `call WindowShouldClose wrt ..plt`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x55555555e487 <main.main_Next>:    call   0x55555555e577 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e48c     <main.main_Next+5>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x0` and is now `0x1`. `rip` was `0x55555555e487` and is now `0x55555555e48c`. The instruction is 5 bytes long (`e8 eb 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 283, line 68: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e48c <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e48e     <main.main_Next+7>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e48c` and is now `0x55555555e48e`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 283, line 69: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x55555555e48e <main.main_Next+7>:    jne    0x55555555e4f4 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e490     <main.main_Next+9>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e48e` and is now `0x55555555e490`. The instruction is 2 bytes long (`75 64`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 283, line 70: `call BeginDrawing wrt ..plt`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x55555555e490 <main.main_Next+9>:    call   0x555555577a80 <BeginDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x5555556514b8     93824993268920         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e495     <main.main_Next+14>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `BeginDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xe3830d20` and is now `0x0`. `rdx` was `0x71c18690` and is now `0x5555556514b8`. `rsi` was `0xbeeb8da01859f727` and is now `0x0`. `rdi` was `0x3c` and is now `0x7fffffffe730`. `r8` was `0x910a2dedab16071a` and is now `0x0`. `r9` was `0x94d049bb133111eb` and is now `0x0`. `r10` was `0x1` and is now `0x0`. `r11` was `0x206` and is now `0x0`. `rip` was `0x55555555e490` and is now `0x55555555e495`. The instruction is 5 bytes long (`e8 eb 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 283, line 71: `mov edi, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e495 <main.main_Next+14>:    mov    edi,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x5555556514b8     93824993268920         r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0xff0e0c08         4279110664             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e49a     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xff0e0c08` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe730` (with a sign that is -6352). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe730` and is now `0xff0e0c08`. `rip` was `0x55555555e495` and is now `0x55555555e49a`. The instruction is 5 bytes long (`bf 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 283, line 72: `call ClearBackground wrt ..plt`

*fill the window*

```text
(gdb) x/i $rip
=> 0x55555555e49a <main.main_Next+19>:    call   0x555555577a10 <ClearBackground>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e49f     <main.main_Next+24>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `ClearBackground wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x2`. `rdx` was `0x5555556514b8` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0xff0e0c08` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x0` and is now `0x1`. `rip` was `0x55555555e49a` and is now `0x55555555e49f`. The instruction is 5 bytes long (`e8 71 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 283, line 73: `xor ebx, ebx`

*begin with row 0*

```text
(gdb) x/i $rip
=> 0x55555555e49f <main.main_Next+24>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4a1     <main.main_Row>     gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555e49f` and is now `0x55555555e4a1`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 283, line 75: `xor r12d, r12d`

*begin with column 0*

```text
(gdb) x/i $rip
=> 0x55555555e4a1 <main.main_Row>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4a4     <main.main_Column>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `0xffffe978` (with a sign that is -5768).
- **Registers:**  `r12` was `0x7fffffffe978` and is now `0x0`. `rip` was `0x55555555e4a1` and is now `0x55555555e4a4`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 283, line 77: `mov eax, GRAY`

*expect a dark field*

```text
(gdb) x/i $rip
=> 0x55555555e4a4 <main.main_Column>:    mov    eax,0xff5a5446
(gdb) stepi
(gdb) info registers
* rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4a9     <main.main_Column+5>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xff5a5446` into `eax`. That fills 4 bytes. Before, `eax` held `0`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0xff5a5446`. `rip` was `0x55555555e4a4` and is now `0x55555555e4a9`. The instruction is 5 bytes long (`b8 46 54 5a ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 283, line 78: `lea r10d, [rbx+r12]`

*row plus column*

```text
(gdb) x/i $rip
=> 0x55555555e4a9 <main.main_Column+5>:    lea    r10d,[rbx+r12*1]
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4ad     <main.main_Column+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `r12` holds `0`. The result `0` goes into `r10d`.
- **Registers:**  `r10` was `0x7fffffffe660` and is now `0x0`. `rip` was `0x55555555e4a9` and is now `0x55555555e4ad`. The instruction is 4 bytes long (`46 8d 14 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 283, line 79: `test r10d, 1`

*is it odd?*

```text
(gdb) x/i $rip
=> 0x55555555e4ad <main.main_Column+9>:    test   r10d,0x1
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4b4     <main.main_Column+1…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It works on each pair of bits. It is an `and`, but the result is thrown away and only the flags stay. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x55555555e4ad` and is now `0x55555555e4b4`. The instruction is 7 bytes long (`41 f7 c2 01 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 283, line 80: `jnz .main_Draw`

*yes, it is dark*

```text
(gdb) x/i $rip
=> 0x55555555e4b4 <main.main_Column+16>:    jne    0x55555555e4bb <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4b6     <main.main_Column+1…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e4b4` and is now `0x55555555e4b6`. The instruction is 2 bytes long (`75 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 283, line 81: `mov eax, WHITE`

*no, it is bright*

```text
(gdb) x/i $rip
=> 0x55555555e4b6 <main.main_Column+18>:    mov    eax,0xffeef0eb
(gdb) stepi
(gdb) info registers
* rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4bb     <main.main_Draw>    gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xffeef0eb` into `eax`. That fills 4 bytes. Before, `eax` held `0xff5a5446`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xff5a5446` and is now `0xffeef0eb`. `rip` was `0x55555555e4b6` and is now `0x55555555e4bb`. The instruction is 5 bytes long (`b8 eb f0 ee ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 283, line 83: `mov r8d, eax`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e4bb <main.main_Draw>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4be     <main.main_Draw+3>   gs_base 0x0                0
* r8  0xffeef0eb         4293849323             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `0xffeef0eb` (with a sign that is -1117973). Before, `r8d` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xffeef0eb`. `rip` was `0x55555555e4bb` and is now `0x55555555e4be`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 283, line 84: `imul edi, r12d, SIZE`

*column in pixels*

```text
(gdb) x/i $rip
=> 0x55555555e4be <main.main_Draw+3>:    imul   edi,r12d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4c2     <main.main_Draw+7>   gs_base 0x0                0
  r8  0xffeef0eb         4293849323             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 0 × 44 = 0. The result goes into `edi`.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x0`. `rip` was `0x55555555e4be` and is now `0x55555555e4c2`. The instruction is 4 bytes long (`41 6b fc 2c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 283, line 85: `add edi, 144`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x55555555e4c2 <main.main_Draw+7>:    add    edi,0x90
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x90               144                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4c8     <main.main_Draw+13>   gs_base 0x0                0
  r8  0xffeef0eb         4293849323           * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `edi` held `0`. The processor calculates 0 + 144 = 144 and puts the result into `edi`.
- **Registers:**  `rdi` was `0x0` and is now `0x90`. `rip` was `0x55555555e4c2` and is now `0x55555555e4c8`. The instruction is 6 bytes long (`81 c7 90 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 283, line 86: `imul esi, ebx, SIZE`

*row in pixels*

```text
(gdb) x/i $rip
=> 0x55555555e4c8 <main.main_Draw+13>:    imul   esi,ebx,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x90               144                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4cb     <main.main_Draw+16>   gs_base 0x0                0
  r8  0xffeef0eb         4293849323           * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 0 × 44 = 0. The result goes into `esi`.
- **Registers:**  `rsi` was `0x1` and is now `0x0`. `rip` was `0x55555555e4c8` and is now `0x55555555e4cb`. The instruction is 3 bytes long (`6b f3 2c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 283, line 87: `add esi, 24`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x55555555e4cb <main.main_Draw+16>:    add    esi,0x18
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x18               24                     r13 0x1                1                      fs     0x0                0
  rdi 0x90               144                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4ce     <main.main_Draw+19>   gs_base 0x0                0
  r8  0xffeef0eb         4293849323           * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `esi` held `0`. The processor calculates 0 + 24 = 24 and puts the result into `esi`.
- **Registers:**  `rsi` was `0x0` and is now `0x18`. `rip` was `0x55555555e4cb` and is now `0x55555555e4ce`. The instruction is 3 bytes long (`83 c6 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 283, line 88: `mov edx, SIZE`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e4ce <main.main_Draw+19>:    mov    edx,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x2c               44                     r12 0x0                0                      es     0x0                0
  rsi 0x18               24                     r13 0x1                1                      fs     0x0                0
  rdi 0x90               144                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4d3     <main.main_Draw+24>   gs_base 0x0                0
  r8  0xffeef0eb         4293849323             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2c`. `rip` was `0x55555555e4ce` and is now `0x55555555e4d3`. The instruction is 5 bytes long (`ba 2c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 283, line 89: `mov ecx, SIZE`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e4d3 <main.main_Draw+24>:    mov    ecx,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x2c               44                     r11 0x1                1                      ds     0x0                0
  rdx 0x2c               44                     r12 0x0                0                      es     0x0                0
  rsi 0x18               24                     r13 0x1                1                      fs     0x0                0
  rdi 0x90               144                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4d8     <main.main_Draw+29>   gs_base 0x0                0
  r8  0xffeef0eb         4293849323             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x2c`. `rip` was `0x55555555e4d3` and is now `0x55555555e4d8`. The instruction is 5 bytes long (`b9 2c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 283, line 90: `call DrawRectangle wrt ..plt`

*draw one field*

```text
(gdb) x/i $rip
=> 0x55555555e4d8 <main.main_Draw+29>:    call   0x5555555a0370 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0x0                0                      es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4dd     <main.main_Draw+34>   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xffeef0eb` and is now `0x1`. `rcx` was `0x2c` and is now `0x0`. `rdx` was `0x2c` and is now `0x555557d8e440`. `rsi` was `0x18` and is now `0x555557d8e440`. `rdi` was `0x90` and is now `0x555555651468`. `r8` was `0xffeef0eb` and is now `0x555557defd00`. `rip` was `0x55555555e4d8` and is now `0x55555555e4dd`. The instruction is 5 bytes long (`e8 93 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 283, line 91: `inc r12d`

*go to the next column*

```text
(gdb) x/i $rip
=> 0x55555555e4dd <main.main_Draw+34>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120       * r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4e0     <main.main_Draw+37>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `r12d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r12` was `0x0` and is now `0x1`. `rip` was `0x55555555e4dd` and is now `0x55555555e4e0`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 283, line 92: `cmp r12d, 8`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x55555555e4e0 <main.main_Draw+37>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4e4     <main.main_Draw+41>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `cmp` compares `r12d`, which holds `1`, with the number `8`. Secretly it subtracts: 1 − 8 = -7. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e4e0` and is now `0x55555555e4e4`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 283, line 93: `jl .main_Column`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x55555555e4e4 <main.main_Draw+41>:    jl     0x55555555e4a4 <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4a4     <main.main_Column>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Column`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555e4e4` and is now `0x55555555e4a4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 283, line 77: `mov eax, GRAY`

*expect a dark field*

```text
(gdb) x/i $rip
=> 0x55555555e4a4 <main.main_Column>:    mov    eax,0xff5a5446
(gdb) stepi
(gdb) info registers
* rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4a9     <main.main_Column+5>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xff5a5446` into `eax`. That fills 4 bytes. Before, `eax` held `1`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0xff5a5446`. `rip` was `0x55555555e4a4` and is now `0x55555555e4a9`. The instruction is 5 bytes long (`b8 46 54 5a ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 283, line 78: `lea r10d, [rbx+r12]`

*row plus column*

```text
(gdb) x/i $rip
=> 0x55555555e4a9 <main.main_Column+5>:    lea    r10d,[rbx+r12*1]
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4ad     <main.main_Column+9>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `r12` holds `1`. The result `1` goes into `r10d`.
- **Registers:**  `r10` was `0x0` and is now `0x1`. `rip` was `0x55555555e4a9` and is now `0x55555555e4ad`. The instruction is 4 bytes long (`46 8d 14 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 283, line 79: `test r10d, 1`

*is it odd?*

```text
(gdb) x/i $rip
=> 0x55555555e4ad <main.main_Column+9>:    test   r10d,0x1
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4b4     <main.main_Column+1…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It works on each pair of bits. It is an `and`, but the result is thrown away and only the flags stay. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x55555555e4ad` and is now `0x55555555e4b4`. The instruction is 7 bytes long (`41 f7 c2 01 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 283, line 80: `jnz .main_Draw`

*yes, it is dark*

```text
(gdb) x/i $rip
=> 0x55555555e4b4 <main.main_Column+16>:    jne    0x55555555e4bb <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4bb     <main.main_Draw>    gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Draw`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555e4b4` and is now `0x55555555e4bb`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 283, line 83: `mov r8d, eax`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e4bb <main.main_Draw>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4be     <main.main_Draw+3>   gs_base 0x0                0
* r8  0xff5a5446         4284109894             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `0xff5a5446` (with a sign that is -10857402). Before, `r8d` held `0x57defd00`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x555557defd00` and is now `0xff5a5446`. `rip` was `0x55555555e4bb` and is now `0x55555555e4be`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 283, line 84: `imul edi, r12d, SIZE`

*column in pixels*

```text
(gdb) x/i $rip
=> 0x55555555e4be <main.main_Draw+3>:    imul   edi,r12d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x2c               44                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4c2     <main.main_Draw+7>   gs_base 0x0                0
  r8  0xff5a5446         4284109894             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 1 × 44 = 44. The result goes into `edi`.
- **Registers:**  `rdi` was `0x555555651468` and is now `0x2c`. `rip` was `0x55555555e4be` and is now `0x55555555e4c2`. The instruction is 4 bytes long (`41 6b fc 2c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 283, line 85: `add edi, 144`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x55555555e4c2 <main.main_Draw+7>:    add    edi,0x90
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0xbc               188                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4c8     <main.main_Draw+13>   gs_base 0x0                0
  r8  0xff5a5446         4284109894             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `edi` held 44 (in hex `0x2c`). The processor calculates 44 + 144 = 188 and puts the result into `edi`.
- **Registers:**  `rdi` was `0x2c` and is now `0xbc`. `rip` was `0x55555555e4c2` and is now `0x55555555e4c8`. The instruction is 6 bytes long (`81 c7 90 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 283, line 86: `imul esi, ebx, SIZE`

*row in pixels*

```text
(gdb) x/i $rip
=> 0x55555555e4c8 <main.main_Draw+13>:    imul   esi,ebx,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0xbc               188                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4cb     <main.main_Draw+16>   gs_base 0x0                0
  r8  0xff5a5446         4284109894           * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 0 × 44 = 0. The result goes into `esi`.
- **Registers:**  `rsi` was `0x555557d8e440` and is now `0x0`. `rip` was `0x55555555e4c8` and is now `0x55555555e4cb`. The instruction is 3 bytes long (`6b f3 2c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 283, line 87: `add esi, 24`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x55555555e4cb <main.main_Draw+16>:    add    esi,0x18
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
* rsi 0x18               24                     r13 0x1                1                      fs     0x0                0
  rdi 0xbc               188                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4ce     <main.main_Draw+19>   gs_base 0x0                0
  r8  0xff5a5446         4284109894           * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `esi` held `0`. The processor calculates 0 + 24 = 24 and puts the result into `esi`.
- **Registers:**  `rsi` was `0x0` and is now `0x18`. `rip` was `0x55555555e4cb` and is now `0x55555555e4ce`. The instruction is 3 bytes long (`83 c6 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 283, line 88: `mov edx, SIZE`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e4ce <main.main_Draw+19>:    mov    edx,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x2c               44                     r12 0x1                1                      es     0x0                0
  rsi 0x18               24                     r13 0x1                1                      fs     0x0                0
  rdi 0xbc               188                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4d3     <main.main_Draw+24>   gs_base 0x0                0
  r8  0xff5a5446         4284109894             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `edx`. That fills 4 bytes. Before, `edx` held `0x57d8e440`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555557d8e440` and is now `0x2c`. `rip` was `0x55555555e4ce` and is now `0x55555555e4d3`. The instruction is 5 bytes long (`ba 2c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 283, line 89: `mov ecx, SIZE`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e4d3 <main.main_Draw+24>:    mov    ecx,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x2c               44                     r11 0x1                1                      ds     0x0                0
  rdx 0x2c               44                     r12 0x1                1                      es     0x0                0
  rsi 0x18               24                     r13 0x1                1                      fs     0x0                0
  rdi 0xbc               188                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4d8     <main.main_Draw+29>   gs_base 0x0                0
  r8  0xff5a5446         4284109894             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x2c`. `rip` was `0x55555555e4d3` and is now `0x55555555e4d8`. The instruction is 5 bytes long (`b9 2c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 283, line 90: `call DrawRectangle wrt ..plt`

*draw one field*

```text
(gdb) x/i $rip
=> 0x55555555e4d8 <main.main_Draw+29>:    call   0x5555555a0370 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0x1                1                      es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4dd     <main.main_Draw+34>   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xff5a5446` and is now `0x1`. `rcx` was `0x2c` and is now `0x0`. `rdx` was `0x2c` and is now `0x555557d8e440`. `rsi` was `0x18` and is now `0x555557d8e440`. `rdi` was `0xbc` and is now `0x555555651468`. `r8` was `0xff5a5446` and is now `0x555557defd00`. `rip` was `0x55555555e4d8` and is now `0x55555555e4dd`. The instruction is 5 bytes long (`e8 93 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 283, line 91: `inc r12d`

*go to the next column*

```text
(gdb) x/i $rip
=> 0x55555555e4dd <main.main_Draw+34>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120       * r12 0x2                2                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4e0     <main.main_Draw+37>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `r12d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r12` was `0x1` and is now `0x2`. `rip` was `0x55555555e4dd` and is now `0x55555555e4e0`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 283, line 92: `cmp r12d, 8`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x55555555e4e0 <main.main_Draw+37>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x2                2                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4e4     <main.main_Draw+41>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `cmp` compares `r12d`, which holds `2`, with the number `8`. Secretly it subtracts: 2 − 8 = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e4e0` and is now `0x55555555e4e4`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 283, line 93: `jl .main_Column`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x55555555e4e4 <main.main_Draw+41>:    jl     0x55555555e4a4 <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x2                2                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4a4     <main.main_Column>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Column`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555e4e4` and is now `0x55555555e4a4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 283, line 77: `mov eax, GRAY`

*expect a dark field*

```text
(gdb) x/i $rip
=> 0x55555555e4a4 <main.main_Column>:    mov    eax,0xff5a5446
(gdb) stepi
(gdb) info registers
* rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x2                2                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4a9     <main.main_Column+5>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xff5a5446` into `eax`. That fills 4 bytes. Before, `eax` held `1`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0xff5a5446`. `rip` was `0x55555555e4a4` and is now `0x55555555e4a9`. The instruction is 5 bytes long (`b8 46 54 5a ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 283, line 78: `lea r10d, [rbx+r12]`

*row plus column*

```text
(gdb) x/i $rip
=> 0x55555555e4a9 <main.main_Column+5>:    lea    r10d,[rbx+r12*1]
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x2                2                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4ad     <main.main_Column+9>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `r12` holds `2`. The result `2` goes into `r10d`.
- **Registers:**  `r10` was `0x1` and is now `0x2`. `rip` was `0x55555555e4a9` and is now `0x55555555e4ad`. The instruction is 4 bytes long (`46 8d 14 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 283, line 79: `test r10d, 1`

*is it odd?*

```text
(gdb) x/i $rip
=> 0x55555555e4ad <main.main_Column+9>:    test   r10d,0x1
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x2                2                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4b4     <main.main_Column+1…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It works on each pair of bits. It is an `and`, but the result is thrown away and only the flags stay. `0000 0000 0000 0000 0000 0000 0000 0010 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x55555555e4ad` and is now `0x55555555e4b4`. The instruction is 7 bytes long (`41 f7 c2 01 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 283, line 80: `jnz .main_Draw`

*yes, it is dark*

```text
(gdb) x/i $rip
=> 0x55555555e4b4 <main.main_Column+16>:    jne    0x55555555e4bb <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x2                2                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4b6     <main.main_Column+1…   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e4b4` and is now `0x55555555e4b6`. The instruction is 2 bytes long (`75 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 283, line 81: `mov eax, WHITE`

*no, it is bright*

```text
(gdb) x/i $rip
=> 0x55555555e4b6 <main.main_Column+18>:    mov    eax,0xffeef0eb
(gdb) stepi
(gdb) info registers
* rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x2                2                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4bb     <main.main_Draw>    gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xffeef0eb` into `eax`. That fills 4 bytes. Before, `eax` held `0xff5a5446`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xff5a5446` and is now `0xffeef0eb`. `rip` was `0x55555555e4b6` and is now `0x55555555e4bb`. The instruction is 5 bytes long (`b8 eb f0 ee ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 283, line 83: `mov r8d, eax`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e4bb <main.main_Draw>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x2                2                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4be     <main.main_Draw+3>   gs_base 0x0                0
* r8  0xffeef0eb         4293849323             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `0xffeef0eb` (with a sign that is -1117973). Before, `r8d` held `0x57defd00`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x555557defd00` and is now `0xffeef0eb`. `rip` was `0x55555555e4bb` and is now `0x55555555e4be`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 283, line 84: `imul edi, r12d, SIZE`

*column in pixels*

```text
(gdb) x/i $rip
=> 0x55555555e4be <main.main_Draw+3>:    imul   edi,r12d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x2                2                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x58               88                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4c2     <main.main_Draw+7>   gs_base 0x0                0
  r8  0xffeef0eb         4293849323           * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 2 × 44 = 88. The result goes into `edi`.
- **Registers:**  `rdi` was `0x555555651468` and is now `0x58`. `rip` was `0x55555555e4be` and is now `0x55555555e4c2`. The instruction is 4 bytes long (`41 6b fc 2c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 283, line 85: `add edi, 144`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x55555555e4c2 <main.main_Draw+7>:    add    edi,0x90
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x2                2                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0xe8               232                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4c8     <main.main_Draw+13>   gs_base 0x0                0
  r8  0xffeef0eb         4293849323           * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `edi` held 88 (in hex `0x58`). The processor calculates 88 + 144 = 232 and puts the result into `edi`.
- **Registers:**  `rdi` was `0x58` and is now `0xe8`. `rip` was `0x55555555e4c2` and is now `0x55555555e4c8`. The instruction is 6 bytes long (`81 c7 90 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 283, line 86: `imul esi, ebx, SIZE`

*row in pixels*

```text
(gdb) x/i $rip
=> 0x55555555e4c8 <main.main_Draw+13>:    imul   esi,ebx,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x2                2                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0xe8               232                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4cb     <main.main_Draw+16>   gs_base 0x0                0
  r8  0xffeef0eb         4293849323           * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 0 × 44 = 0. The result goes into `esi`.
- **Registers:**  `rsi` was `0x555557d8e440` and is now `0x0`. `rip` was `0x55555555e4c8` and is now `0x55555555e4cb`. The instruction is 3 bytes long (`6b f3 2c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 283, line 87: `add esi, 24`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x55555555e4cb <main.main_Draw+16>:    add    esi,0x18
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x2                2                      es     0x0                0
* rsi 0x18               24                     r13 0x1                1                      fs     0x0                0
  rdi 0xe8               232                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4ce     <main.main_Draw+19>   gs_base 0x0                0
  r8  0xffeef0eb         4293849323           * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `esi` held `0`. The processor calculates 0 + 24 = 24 and puts the result into `esi`.
- **Registers:**  `rsi` was `0x0` and is now `0x18`. `rip` was `0x55555555e4cb` and is now `0x55555555e4ce`. The instruction is 3 bytes long (`83 c6 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 283, line 88: `mov edx, SIZE`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e4ce <main.main_Draw+19>:    mov    edx,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x2c               44                     r12 0x2                2                      es     0x0                0
  rsi 0x18               24                     r13 0x1                1                      fs     0x0                0
  rdi 0xe8               232                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4d3     <main.main_Draw+24>   gs_base 0x0                0
  r8  0xffeef0eb         4293849323             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `edx`. That fills 4 bytes. Before, `edx` held `0x57d8e440`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555557d8e440` and is now `0x2c`. `rip` was `0x55555555e4ce` and is now `0x55555555e4d3`. The instruction is 5 bytes long (`ba 2c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 283, line 89: `mov ecx, SIZE`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e4d3 <main.main_Draw+24>:    mov    ecx,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
* rcx 0x2c               44                     r11 0x1                1                      ds     0x0                0
  rdx 0x2c               44                     r12 0x2                2                      es     0x0                0
  rsi 0x18               24                     r13 0x1                1                      fs     0x0                0
  rdi 0xe8               232                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4d8     <main.main_Draw+29>   gs_base 0x0                0
  r8  0xffeef0eb         4293849323             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x2c`. `rip` was `0x55555555e4d3` and is now `0x55555555e4d8`. The instruction is 5 bytes long (`b9 2c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 283, line 90: `call DrawRectangle wrt ..plt`

*draw one field*

```text
(gdb) x/i $rip
=> 0x55555555e4d8 <main.main_Draw+29>:    call   0x5555555a0370 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0x2                2                      es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4dd     <main.main_Draw+34>   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xffeef0eb` and is now `0x1`. `rcx` was `0x2c` and is now `0x0`. `rdx` was `0x2c` and is now `0x555557d8e440`. `rsi` was `0x18` and is now `0x555557d8e440`. `rdi` was `0xe8` and is now `0x555555651468`. `r8` was `0xffeef0eb` and is now `0x555557defd00`. `rip` was `0x55555555e4d8` and is now `0x55555555e4dd`. The instruction is 5 bytes long (`e8 93 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 283, line 91: `inc r12d`

*go to the next column*

```text
(gdb) x/i $rip
=> 0x55555555e4dd <main.main_Draw+34>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120       * r12 0x3                3                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4e0     <main.main_Draw+37>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `r12d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r12` was `0x2` and is now `0x3`. `rip` was `0x55555555e4dd` and is now `0x55555555e4e0`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 283, line 92: `cmp r12d, 8`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x55555555e4e0 <main.main_Draw+37>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x3                3                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4e4     <main.main_Draw+41>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `cmp` compares `r12d`, which holds `3`, with the number `8`. Secretly it subtracts: 3 − 8 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555e4e0` and is now `0x55555555e4e4`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 283, line 93: `jl .main_Column`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x55555555e4e4 <main.main_Draw+41>:    jl     0x55555555e4a4 <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x3                3                      es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
  rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4a4     <main.main_Column>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x000055555555e460
(gdb) x/6xb 0x555555646010
0x555555646010:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Column`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555e4e4` and is now `0x55555555e4a4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 29 to 150 of the 152 steps of `colors`.** You find all of them in the extra book [47-window.pdf](../textbook/steps/47-window.pdf).

**This page shows the steps 1 to 64 of the 283 steps of `board`.** You find all of them in the extra book [47-window.pdf](../textbook/steps/47-window.pdf).

---

## More Programs

The extra book [47-window.pdf](../textbook/steps/47-window.pdf) shows the steps of the other programs of this chapter, too: `broken` (28), `fixed` (28), `flag` (40), `hud` (44), `stairs` (119), `target` (84).

[Back to Week 67](WEEK067.md)
