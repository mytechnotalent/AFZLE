# Week 76a: Every Line and Every Step in GDB

This is the second notebook of [Week 76](WEEK076.md), *Projection: What Is Behind Us, a Cube and the Graphics Card*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 75a](../WEEK075/WEEK075a.md) has stopped. There you also find the source code of `cube`, and the way into `gdb`.

#### Step 48 of 337, line 89: `lea rdi, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <Draw_Edges.Draw_Edges_Next+18>:    lea    rdi,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2077     93824993861751         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xb                11                     fs     0x0                0
* rdi 0x5555556e2021     93824993861665         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf4     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `rax` holds 12 (in hex `0xc`). The result `0x5555556e2021` goes into `rdi`. This is the address of `Cube_Corners+12`.
- **Registers:**  `rdi` was `0x555558043440` and is now `0x5555556e2021`. `rip` was `0x555555562bf0` and is now `0x555555562bf4`. The instruction is 4 bytes long (`48 8d 3c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 337, line 90: `lea rsi, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Draw_Edges.Draw_Edges_Next+22>:    lea    rsi,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2077     93824993861751         es     0x0                0
* rsi 0x5555556e202d     93824993861677         r13 0xb                11                     fs     0x0                0
  rdi 0x5555556e2021     93824993861665         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `r10` holds 24 (in hex `0x18`). The result `0x5555556e202d` goes into `rsi`. This is the address of `Cube_Corners+24`.
- **Registers:**  `rsi` was `0x555558043440` and is now `0x5555556e202d`. `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`4a 8d 34 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 337, line 91: `mov edx, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Draw_Edges.Draw_Edges_Next+26>:    mov    edx,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0xff88ff39         4287168313             r12 0x5555556e2077     93824993861751         es     0x0                0
  rsi 0x5555556e202d     93824993861677         r13 0xb                11                     fs     0x0                0
  rdi 0x5555556e2021     93824993861665         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bfd     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It puts the number `0xff88ff39` into `edx`. That fills 4 bytes. Before, `edx` held `0x55905ee8`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905ee8` and is now `0xff88ff39`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`ba 39 ff 88 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 337, line 92: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Draw_Edges.Draw_Edges_Next+31>:    call   0x555555565daf <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0x555555905ee8     93824996105960         r12 0x5555556e2077     93824993861751         es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0xb                11                     fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c02     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43710000, 0x0, 0x0, 0x0}, v2_double = {0x43710000, 0x0}, v16_int8 = {0x0, 0x0, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43710000, 0x0, 0x0, 0x0}, v2_int64 = {0x43710000, 0x0}, uint128 = 0x43710000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f87fe7a, 0x0, 0x0, 0x0}, v2_double = {0x3f87fe7a, 0x0}, v16_int8 = {0x7a, 0xfe, 0x87, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f87fe7a, 0x0, 0x0, 0x0}, v2_int64 = {0x3f87fe7a, 0x0}, uint128 = 0x3f87fe7a}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4371d1b2, 0x0, 0x0, 0x0}, v2_double = {0x4371d1b2, 0x0}, v16_int8 = {0xb2, 0xd1, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4371d1b2, 0x0, 0x0, 0x0}, v2_int64 = {0x4371d1b2, 0x0}, uint128 = 0x4371d1b2}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3fee, 0xc21c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3fee, 0xc21c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc21c3fee, 0x0, 0x0, 0x0}, v2_double = {0xc21c3fee, 0x0}, v16_int8 = {0xee, 0x3f, 0x1c, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x3fee, 0xc21c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc21c3fee, 0x0, 0x0, 0x0}, v2_int64 = {0xc21c3fee, 0x0}, uint128 = 0xc21c3fee}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc` and is now `0x555555905ee8`. `rdx` was `0xff88ff39` and is now `0x555555905ee8`. `rsi` was `0x5555556e202d` and is now `0x555558043440`. `rdi` was `0x5555556e2021` and is now `0x555558043440`. `rip` was `0x555555562bfd` and is now `0x555555562c02`. The instruction is 5 bytes long (`e8 ad 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 337, line 93: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x555555562c02 <Draw_Edges.Draw_Edges_Next+36>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960       * r12 0x5555556e2079     93824993861753         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xb                11                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c06     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r12` held `0x5555556e2077`. The processor calculates 0x5555556e2077 + 2 = 0x5555556e2079 and puts the result into `r12`.
- **Registers:**  `r12` was `0x5555556e2077` and is now `0x5555556e2079`. `rip` was `0x555555562c02` and is now `0x555555562c06`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 337, line 94: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Edges.Draw_Edges_Next+40>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2079     93824993861753         es     0x0                0
  rsi 0x555558043440     93825037251648       * r13 0xa                10                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r13d` held 11 (in hex `0xb`). `dec` subtracts 1, and now it holds 10 (in hex `0xa`).
- **Registers:**  `r13` was `0xb` and is now `0xa`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 337, line 95: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c09 <Draw_Edges.Draw_Edges_Next+43>:    jne    0x555555562bde <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2079     93824993861753         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xa                10                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bde     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562bde`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 337, line 85: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bde <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x5555556e2079
0x5555556e2079:    0x02
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2079     93824993861753         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xa                10                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2079
0x5555556e2079:    0x02
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2079`. That is the address: `0x5555556e2079`. That is the place that we call `Cube_Edges+4`. It takes the small number `2` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `rax` was `0x555555905ee8` and is now `0x2`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2079` (`Cube_Edges+4`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 56 of 337, line 86: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562be3 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2079     93824993861753         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xa                10                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be6     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 2 × 12 = 24. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0x18`. `rip` was `0x555555562be3` and is now `0x555555562be6`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 337, line 87: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x555555562be6 <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x5555556e207a
0x5555556e207a:    0x03
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x3                3                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2079     93824993861753         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xa                10                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e207a
0x5555556e207a:    0x03
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2079`. It calculates `r12+0x1` and gets `0x5555556e207a`. That is the place that we call `Cube_Edges+5`. It takes the small number `3` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `3`.
- **Registers:**  `r10` was `0x18` and is now `0x3`. `rip` was `0x555555562be6` and is now `0x555555562bec`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e207a` (`Cube_Edges+5`): `03`. The lowest byte stands first. Reading does not change them.

#### Step 58 of 337, line 88: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562bec <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2079     93824993861753         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xa                10                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 3 × 12 = 36. The result goes into `r10d`.
- **Registers:**  `r10` was `0x3` and is now `0x24`. `rip` was `0x555555562bec` and is now `0x555555562bf0`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 337, line 89: `lea rdi, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <Draw_Edges.Draw_Edges_Next+18>:    lea    rdi,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2079     93824993861753         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xa                10                     fs     0x0                0
* rdi 0x5555556e202d     93824993861677         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf4     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `rax` holds 24 (in hex `0x18`). The result `0x5555556e202d` goes into `rdi`. This is the address of `Cube_Corners+24`.
- **Registers:**  `rdi` was `0x555558043440` and is now `0x5555556e202d`. `rip` was `0x555555562bf0` and is now `0x555555562bf4`. The instruction is 4 bytes long (`48 8d 3c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 337, line 90: `lea rsi, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Draw_Edges.Draw_Edges_Next+22>:    lea    rsi,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2079     93824993861753         es     0x0                0
* rsi 0x5555556e2039     93824993861689         r13 0xa                10                     fs     0x0                0
  rdi 0x5555556e202d     93824993861677         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `r10` holds 36 (in hex `0x24`). The result `0x5555556e2039` goes into `rsi`. This is the address of `Cube_Corners+36`.
- **Registers:**  `rsi` was `0x555558043440` and is now `0x5555556e2039`. `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`4a 8d 34 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 337, line 91: `mov edx, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Draw_Edges.Draw_Edges_Next+26>:    mov    edx,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0xff88ff39         4287168313             r12 0x5555556e2079     93824993861753         es     0x0                0
  rsi 0x5555556e2039     93824993861689         r13 0xa                10                     fs     0x0                0
  rdi 0x5555556e202d     93824993861677         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bfd     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It puts the number `0xff88ff39` into `edx`. That fills 4 bytes. Before, `edx` held `0x55905ee8`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905ee8` and is now `0xff88ff39`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`ba 39 ff 88 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 337, line 92: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Draw_Edges.Draw_Edges_Next+31>:    call   0x555555565daf <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0x555555905ee8     93824996105960         r12 0x5555556e2079     93824993861753         es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0xa                10                     fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c02     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff62b, 0x0}, v16_int8 = {0x2b, 0xf6, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff62b, 0x0}, uint128 = 0xbf7ff62b}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x8000, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8000, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x439c8000, 0x0, 0x0, 0x0}, v2_double = {0x439c8000, 0x0}, v16_int8 = {0x0, 0x80, 0x9c, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x8000, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x439c8000, 0x0, 0x0, 0x0}, v2_int64 = {0x439c8000, 0x0}, uint128 = 0x439c8000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f879ff3, 0x0, 0x0, 0x0}, v2_double = {0x3f879ff3, 0x0}, v16_int8 = {0xf3, 0x9f, 0x87, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f879ff3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f879ff3, 0x0}, uint128 = 0x3f879ff3}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x437163ab, 0x0, 0x0, 0x0}, v2_double = {0x437163ab, 0x0}, v16_int8 = {0xab, 0x63, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x437163ab, 0x0, 0x0, 0x0}, v2_int64 = {0x437163ab, 0x0}, uint128 = 0x437163ab}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x86ca, 0xc292, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x86ca, 0xc292, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc29286ca, 0x0, 0x0, 0x0}, v2_double = {0xc29286ca, 0x0}, v16_int8 = {0xca, 0x86, 0x92, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x86ca, 0xc292, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc29286ca, 0x0, 0x0, 0x0}, v2_int64 = {0xc29286ca, 0x0}, uint128 = 0xc29286ca}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x18` and is now `0x555555905ee8`. `rdx` was `0xff88ff39` and is now `0x555555905ee8`. `rsi` was `0x5555556e2039` and is now `0x555558043440`. `rdi` was `0x5555556e202d` and is now `0x555558043440`. `rip` was `0x555555562bfd` and is now `0x555555562c02`. The instruction is 5 bytes long (`e8 ad 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 337, line 93: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x555555562c02 <Draw_Edges.Draw_Edges_Next+36>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960       * r12 0x5555556e207b     93824993861755         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xa                10                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c06     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r12` held `0x5555556e2079`. The processor calculates 0x5555556e2079 + 2 = 0x5555556e207b and puts the result into `r12`.
- **Registers:**  `r12` was `0x5555556e2079` and is now `0x5555556e207b`. `rip` was `0x555555562c02` and is now `0x555555562c06`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 337, line 94: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Edges.Draw_Edges_Next+40>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207b     93824993861755         es     0x0                0
  rsi 0x555558043440     93825037251648       * r13 0x9                9                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r13d` held 10 (in hex `0xa`). `dec` subtracts 1, and now it holds `9`.
- **Registers:**  `r13` was `0xa` and is now `0x9`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 337, line 95: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c09 <Draw_Edges.Draw_Edges_Next+43>:    jne    0x555555562bde <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207b     93824993861755         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x9                9                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bde     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562bde`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 337, line 85: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bde <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x5555556e207b
0x5555556e207b:    0x03
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207b     93824993861755         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x9                9                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e207b
0x5555556e207b:    0x03
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e207b`. That is the address: `0x5555556e207b`. That is the place that we call `Cube_Edges+6`. It takes the small number `3` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `3`.
- **Registers:**  `rax` was `0x555555905ee8` and is now `0x3`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e207b` (`Cube_Edges+6`): `03`. The lowest byte stands first. Reading does not change them.

#### Step 67 of 337, line 86: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562be3 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x24               36                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207b     93824993861755         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x9                9                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be6     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 3 × 12 = 36. The result goes into `eax`.
- **Registers:**  `rax` was `0x3` and is now `0x24`. `rip` was `0x555555562be3` and is now `0x555555562be6`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 337, line 87: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x555555562be6 <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x5555556e207c
0x5555556e207c:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x24               36                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x0                0                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207b     93824993861755         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x9                9                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e207c
0x5555556e207c:    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e207b`. It calculates `r12+0x1` and gets `0x5555556e207c`. That is the place that we call `Cube_Edges+7`. It takes the small number `0` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r10` was `0x24` and is now `0x0`. `rip` was `0x555555562be6` and is now `0x555555562bec`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e207c` (`Cube_Edges+7`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 69 of 337, line 88: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562bec <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x24               36                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x0                0                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207b     93824993861755         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x9                9                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 0 × 12 = 0. The result goes into `r10d`.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf0`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 337, line 89: `lea rdi, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <Draw_Edges.Draw_Edges_Next+18>:    lea    rdi,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x24               36                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x0                0                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207b     93824993861755         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x9                9                      fs     0x0                0
* rdi 0x5555556e2039     93824993861689         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf4     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `rax` holds 36 (in hex `0x24`). The result `0x5555556e2039` goes into `rdi`. This is the address of `Cube_Corners+36`.
- **Registers:**  `rdi` was `0x555558043440` and is now `0x5555556e2039`. `rip` was `0x555555562bf0` and is now `0x555555562bf4`. The instruction is 4 bytes long (`48 8d 3c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 337, line 90: `lea rsi, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Draw_Edges.Draw_Edges_Next+22>:    lea    rsi,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x24               36                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x0                0                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207b     93824993861755         es     0x0                0
* rsi 0x5555556e2015     93824993861653         r13 0x9                9                      fs     0x0                0
  rdi 0x5555556e2039     93824993861689         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `r10` holds `0`. The result `0x5555556e2015` goes into `rsi`. This is the address of `Cube_Corners`.
- **Registers:**  `rsi` was `0x555558043440` and is now `0x5555556e2015`. `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`4a 8d 34 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 337, line 91: `mov edx, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Draw_Edges.Draw_Edges_Next+26>:    mov    edx,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x24               36                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x0                0                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0xff88ff39         4287168313             r12 0x5555556e207b     93824993861755         es     0x0                0
  rsi 0x5555556e2015     93824993861653         r13 0x9                9                      fs     0x0                0
  rdi 0x5555556e2039     93824993861689         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bfd     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It puts the number `0xff88ff39` into `edx`. That fills 4 bytes. Before, `edx` held `0x55905ee8`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905ee8` and is now `0xff88ff39`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`ba 39 ff 88 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 337, line 92: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Draw_Edges.Draw_Edges_Next+31>:    call   0x555555565daf <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x0                0                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0x555555905ee8     93824996105960         r12 0x5555556e207b     93824993861755         es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x9                9                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c02     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff2e4, 0x0}, v16_int8 = {0xe4, 0xf2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff2e4, 0x0}, uint128 = 0xbf7ff2e4}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x439d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x439d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x439d0000, 0x0, 0x0, 0x0}, v2_double = {0x439d0000, 0x0}, v16_int8 = {0x0, 0x0, 0x9d, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x439d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x439d0000, 0x0, 0x0, 0x0}, v2_int64 = {0x439d0000, 0x0}, uint128 = 0x439d0000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff62b, 0x0}, v16_int8 = {0x2b, 0xf6, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff62b, 0x0}, uint128 = 0xbf7ff62b}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xe1be, 0x3fc4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe1be, 0x3fc4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc4e1be, 0x0, 0x0, 0x0}, v2_double = {0x3fc4e1be, 0x0}, v16_int8 = {0xbe, 0xe1, 0xc4, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe1be, 0x3fc4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc4e1be, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc4e1be, 0x0}, uint128 = 0x3fc4e1be}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x5834, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5834, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x439c5834, 0x0, 0x0, 0x0}, v2_double = {0x439c5834, 0x0}, v16_int8 = {0x34, 0x58, 0x9c, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x5834, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x439c5834, 0x0, 0x0, 0x0}, v2_int64 = {0x439c5834, 0x0}, uint128 = 0x439c5834}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x1f9a, 0xc293, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1f9a, 0xc293, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2931f9a, 0x0, 0x0, 0x0}, v2_double = {0xc2931f9a, 0x0}, v16_int8 = {0x9a, 0x1f, 0x93, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x1f9a, 0xc293, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2931f9a, 0x0, 0x0, 0x0}, v2_int64 = {0xc2931f9a, 0x0}, uint128 = 0xc2931f9a}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x24` and is now `0x555555905ee8`. `rdx` was `0xff88ff39` and is now `0x555555905ee8`. `rsi` was `0x5555556e2015` and is now `0x555558043440`. `rdi` was `0x5555556e2039` and is now `0x555558043440`. `rip` was `0x555555562bfd` and is now `0x555555562c02`. The instruction is 5 bytes long (`e8 ad 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 74 of 337, line 93: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x555555562c02 <Draw_Edges.Draw_Edges_Next+36>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x0                0                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960       * r12 0x5555556e207d     93824993861757         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x9                9                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c06     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r12` held `0x5555556e207b`. The processor calculates 0x5555556e207b + 2 = 0x5555556e207d and puts the result into `r12`.
- **Registers:**  `r12` was `0x5555556e207b` and is now `0x5555556e207d`. `rip` was `0x555555562c02` and is now `0x555555562c06`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 337, line 94: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Edges.Draw_Edges_Next+40>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x0                0                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207d     93824993861757         es     0x0                0
  rsi 0x555558043440     93825037251648       * r13 0x8                8                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r13d` held `9`. `dec` subtracts 1, and now it holds `8`.
- **Registers:**  `r13` was `0x9` and is now `0x8`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 337, line 95: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c09 <Draw_Edges.Draw_Edges_Next+43>:    jne    0x555555562bde <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x0                0                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207d     93824993861757         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x8                8                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bde     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562bde`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 337, line 85: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bde <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x5555556e207d
0x5555556e207d:    0x04
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x0                0                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207d     93824993861757         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x8                8                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e207d
0x5555556e207d:    0x04
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e207d`. That is the address: `0x5555556e207d`. That is the place that we call `Cube_Edges+8`. It takes the small number `4` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `4`.
- **Registers:**  `rax` was `0x555555905ee8` and is now `0x4`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e207d` (`Cube_Edges+8`): `04`. The lowest byte stands first. Reading does not change them.

#### Step 78 of 337, line 86: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562be3 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x30               48                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x0                0                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207d     93824993861757         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x8                8                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be6     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 4 × 12 = 48. The result goes into `eax`.
- **Registers:**  `rax` was `0x4` and is now `0x30`. `rip` was `0x555555562be3` and is now `0x555555562be6`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 337, line 87: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x555555562be6 <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x5555556e207e
0x5555556e207e:    0x05
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x5                5                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207d     93824993861757         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x8                8                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e207e
0x5555556e207e:    0x05
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e207d`. It calculates `r12+0x1` and gets `0x5555556e207e`. That is the place that we call `Cube_Edges+9`. It takes the small number `5` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `5`.
- **Registers:**  `r10` was `0x0` and is now `0x5`. `rip` was `0x555555562be6` and is now `0x555555562bec`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e207e` (`Cube_Edges+9`): `05`. The lowest byte stands first. Reading does not change them.

#### Step 80 of 337, line 88: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562bec <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207d     93824993861757         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x8                8                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 5 × 12 = 60. The result goes into `r10d`.
- **Registers:**  `r10` was `0x5` and is now `0x3c`. `rip` was `0x555555562bec` and is now `0x555555562bf0`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 337, line 89: `lea rdi, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <Draw_Edges.Draw_Edges_Next+18>:    lea    rdi,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207d     93824993861757         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x8                8                      fs     0x0                0
* rdi 0x5555556e2045     93824993861701         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf4     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `rax` holds 48 (in hex `0x30`). The result `0x5555556e2045` goes into `rdi`. This is the address of `Cube_Corners+48`.
- **Registers:**  `rdi` was `0x555558043440` and is now `0x5555556e2045`. `rip` was `0x555555562bf0` and is now `0x555555562bf4`. The instruction is 4 bytes long (`48 8d 3c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 337, line 90: `lea rsi, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Draw_Edges.Draw_Edges_Next+22>:    lea    rsi,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207d     93824993861757         es     0x0                0
* rsi 0x5555556e2051     93824993861713         r13 0x8                8                      fs     0x0                0
  rdi 0x5555556e2045     93824993861701         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `r10` holds 60 (in hex `0x3c`). The result `0x5555556e2051` goes into `rsi`. This is the address of `Cube_Corners+60`.
- **Registers:**  `rsi` was `0x555558043440` and is now `0x5555556e2051`. `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`4a 8d 34 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 337, line 91: `mov edx, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Draw_Edges.Draw_Edges_Next+26>:    mov    edx,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0xff88ff39         4287168313             r12 0x5555556e207d     93824993861757         es     0x0                0
  rsi 0x5555556e2051     93824993861713         r13 0x8                8                      fs     0x0                0
  rdi 0x5555556e2045     93824993861701         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bfd     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It puts the number `0xff88ff39` into `edx`. That fills 4 bytes. Before, `edx` held `0x55905ee8`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905ee8` and is now `0xff88ff39`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`ba 39 ff 88 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 337, line 92: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Draw_Edges.Draw_Edges_Next+31>:    call   0x555555565daf <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0x555555905ee8     93824996105960         r12 0x5555556e207d     93824993861757         es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x8                8                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c02     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_double = {0xbf7fef9d, 0x0}, v16_int8 = {0x9d, 0xef, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fef9d, 0x0}, uint128 = 0xbf7fef9d}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43070000, 0x0, 0x0, 0x0}, v2_double = {0x43070000, 0x0}, v16_int8 = {0x0, 0x0, 0x7, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43070000, 0x0, 0x0, 0x0}, v2_int64 = {0x43070000, 0x0}, uint128 = 0x43070000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff2e4, 0x0}, v16_int8 = {0xe4, 0xf2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff2e4, 0x0}, uint128 = 0xbf7ff2e4}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xbbc5, 0x3fec, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbbc5, 0x3fec, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fecbbc5, 0x0, 0x0, 0x0}, v2_double = {0x3fecbbc5, 0x0}, v16_int8 = {0xc5, 0xbb, 0xec, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xbbc5, 0x3fec, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fecbbc5, 0x0, 0x0, 0x0}, v2_int64 = {0x3fecbbc5, 0x0}, uint128 = 0x3fecbbc5}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x41b1, 0x4322, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x41b1, 0x4322, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x432241b1, 0x0, 0x0, 0x0}, v2_double = {0x432241b1, 0x0}, v16_int8 = {0xb1, 0x41, 0x22, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x41b1, 0x4322, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x432241b1, 0x0, 0x0, 0x0}, v2_int64 = {0x432241b1, 0x0}, uint128 = 0x432241b1}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6f00, 0x425a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6f00, 0x425a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x425a6f00, 0x0, 0x0, 0x0}, v2_double = {0x425a6f00, 0x0}, v16_int8 = {0x0, 0x6f, 0x5a, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6f00, 0x425a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x425a6f00, 0x0, 0x0, 0x0}, v2_int64 = {0x425a6f00, 0x0}, uint128 = 0x425a6f00}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x30` and is now `0x555555905ee8`. `rdx` was `0xff88ff39` and is now `0x555555905ee8`. `rsi` was `0x5555556e2051` and is now `0x555558043440`. `rdi` was `0x5555556e2045` and is now `0x555558043440`. `rip` was `0x555555562bfd` and is now `0x555555562c02`. The instruction is 5 bytes long (`e8 ad 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 85 of 337, line 93: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x555555562c02 <Draw_Edges.Draw_Edges_Next+36>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960       * r12 0x5555556e207f     93824993861759         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x8                8                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c06     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r12` held `0x5555556e207d`. The processor calculates 0x5555556e207d + 2 = 0x5555556e207f and puts the result into `r12`.
- **Registers:**  `r12` was `0x5555556e207d` and is now `0x5555556e207f`. `rip` was `0x555555562c02` and is now `0x555555562c06`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 337, line 94: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Edges.Draw_Edges_Next+40>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207f     93824993861759         es     0x0                0
  rsi 0x555558043440     93825037251648       * r13 0x7                7                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r13d` held `8`. `dec` subtracts 1, and now it holds `7`.
- **Registers:**  `r13` was `0x8` and is now `0x7`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 337, line 95: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c09 <Draw_Edges.Draw_Edges_Next+43>:    jne    0x555555562bde <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207f     93824993861759         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x7                7                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bde     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562bde`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 337, line 85: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bde <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x5555556e207f
0x5555556e207f:    0x05
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207f     93824993861759         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x7                7                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e207f
0x5555556e207f:    0x05
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e207f`. That is the address: `0x5555556e207f`. That is the place that we call `Cube_Edges+10`. It takes the small number `5` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `5`.
- **Registers:**  `rax` was `0x555555905ee8` and is now `0x5`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e207f` (`Cube_Edges+10`): `05`. The lowest byte stands first. Reading does not change them.

#### Step 89 of 337, line 86: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562be3 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x3c               60                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207f     93824993861759         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x7                7                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be6     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 5 × 12 = 60. The result goes into `eax`.
- **Registers:**  `rax` was `0x5` and is now `0x3c`. `rip` was `0x555555562be3` and is now `0x555555562be6`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 337, line 87: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x555555562be6 <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x5555556e2080
0x5555556e2080:    0x06
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x6                6                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207f     93824993861759         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x7                7                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2080
0x5555556e2080:    0x06
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e207f`. It calculates `r12+0x1` and gets `0x5555556e2080`. That is the place that we call `Cube_Edges+11`. It takes the small number `6` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `6`.
- **Registers:**  `r10` was `0x3c` and is now `0x6`. `rip` was `0x555555562be6` and is now `0x555555562bec`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2080` (`Cube_Edges+11`): `06`. The lowest byte stands first. Reading does not change them.

#### Step 91 of 337, line 88: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562bec <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207f     93824993861759         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x7                7                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 6 × 12 = 72. The result goes into `r10d`.
- **Registers:**  `r10` was `0x6` and is now `0x48`. `rip` was `0x555555562bec` and is now `0x555555562bf0`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 337, line 89: `lea rdi, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <Draw_Edges.Draw_Edges_Next+18>:    lea    rdi,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207f     93824993861759         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x7                7                      fs     0x0                0
* rdi 0x5555556e2051     93824993861713         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf4     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `rax` holds 60 (in hex `0x3c`). The result `0x5555556e2051` goes into `rdi`. This is the address of `Cube_Corners+60`.
- **Registers:**  `rdi` was `0x555558043440` and is now `0x5555556e2051`. `rip` was `0x555555562bf0` and is now `0x555555562bf4`. The instruction is 4 bytes long (`48 8d 3c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 337, line 90: `lea rsi, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Draw_Edges.Draw_Edges_Next+22>:    lea    rsi,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e207f     93824993861759         es     0x0                0
* rsi 0x5555556e205d     93824993861725         r13 0x7                7                      fs     0x0                0
  rdi 0x5555556e2051     93824993861713         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `r10` holds 72 (in hex `0x48`). The result `0x5555556e205d` goes into `rsi`. This is the address of `Cube_Corners+72`.
- **Registers:**  `rsi` was `0x555558043440` and is now `0x5555556e205d`. `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`4a 8d 34 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 337, line 91: `mov edx, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Draw_Edges.Draw_Edges_Next+26>:    mov    edx,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0xff88ff39         4287168313             r12 0x5555556e207f     93824993861759         es     0x0                0
  rsi 0x5555556e205d     93824993861725         r13 0x7                7                      fs     0x0                0
  rdi 0x5555556e2051     93824993861713         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bfd     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It puts the number `0xff88ff39` into `edx`. That fills 4 bytes. Before, `edx` held `0x55905ee8`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905ee8` and is now `0xff88ff39`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`ba 39 ff 88 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 337, line 92: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Draw_Edges.Draw_Edges_Next+31>:    call   0x555555565daf <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0x555555905ee8     93824996105960         r12 0x5555556e207f     93824993861759         es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x7                7                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c02     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fec56, 0x0, 0x0, 0x0}, v2_double = {0xbf7fec56, 0x0}, v16_int8 = {0x56, 0xec, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fec56, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fec56, 0x0}, uint128 = 0xbf7fec56}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43060000, 0x0, 0x0, 0x0}, v2_double = {0x43060000, 0x0}, v16_int8 = {0x0, 0x0, 0x6, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43060000, 0x0, 0x0, 0x0}, v2_int64 = {0x43060000, 0x0}, uint128 = 0x43060000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_double = {0xbf7fef9d, 0x0}, v16_int8 = {0x9d, 0xef, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fef9d, 0x0}, uint128 = 0xbf7fef9d}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x6a55, 0x3f99, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6a55, 0x3f99, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f996a55, 0x0, 0x0, 0x0}, v2_double = {0x3f996a55, 0x0}, v16_int8 = {0x55, 0x6a, 0x99, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x6a55, 0x3f99, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f996a55, 0x0, 0x0, 0x0}, v2_int64 = {0x3f996a55, 0x0}, uint128 = 0x3f996a55}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x8c78, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8c78, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43068c78, 0x0, 0x0, 0x0}, v2_double = {0x43068c78, 0x0}, v16_int8 = {0x78, 0x8c, 0x6, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x8c78, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43068c78, 0x0, 0x0, 0x0}, v2_int64 = {0x43068c78, 0x0}, uint128 = 0x43068c78}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa0a0, 0x425b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa0a0, 0x425b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x425ba0a0, 0x0, 0x0, 0x0}, v2_double = {0x425ba0a0, 0x0}, v16_int8 = {0xa0, 0xa0, 0x5b, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xa0a0, 0x425b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x425ba0a0, 0x0, 0x0, 0x0}, v2_int64 = {0x425ba0a0, 0x0}, uint128 = 0x425ba0a0}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3c` and is now `0x555555905ee8`. `rdx` was `0xff88ff39` and is now `0x555555905ee8`. `rsi` was `0x5555556e205d` and is now `0x555558043440`. `rdi` was `0x5555556e2051` and is now `0x555558043440`. `rip` was `0x555555562bfd` and is now `0x555555562c02`. The instruction is 5 bytes long (`e8 ad 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 96 of 337, line 93: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x555555562c02 <Draw_Edges.Draw_Edges_Next+36>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960       * r12 0x5555556e2081     93824993861761         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x7                7                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c06     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r12` held `0x5555556e207f`. The processor calculates 0x5555556e207f + 2 = 0x5555556e2081 and puts the result into `r12`.
- **Registers:**  `r12` was `0x5555556e207f` and is now `0x5555556e2081`. `rip` was `0x555555562c02` and is now `0x555555562c06`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 337, line 94: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Edges.Draw_Edges_Next+40>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2081     93824993861761         es     0x0                0
  rsi 0x555558043440     93825037251648       * r13 0x6                6                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r13d` held `7`. `dec` subtracts 1, and now it holds `6`.
- **Registers:**  `r13` was `0x7` and is now `0x6`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 337, line 95: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c09 <Draw_Edges.Draw_Edges_Next+43>:    jne    0x555555562bde <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2081     93824993861761         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x6                6                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bde     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562bde`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 337, line 85: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bde <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x5555556e2081
0x5555556e2081:    0x06
(gdb) stepi
(gdb) info registers
* rax 0x6                6                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2081     93824993861761         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x6                6                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2081
0x5555556e2081:    0x06
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2081`. That is the address: `0x5555556e2081`. That is the place that we call `Cube_Edges+12`. It takes the small number `6` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `6`.
- **Registers:**  `rax` was `0x555555905ee8` and is now `0x6`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2081` (`Cube_Edges+12`): `06`. The lowest byte stands first. Reading does not change them.

#### Step 100 of 337, line 86: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562be3 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x48               72                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2081     93824993861761         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x6                6                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be6     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 6 × 12 = 72. The result goes into `eax`.
- **Registers:**  `rax` was `0x6` and is now `0x48`. `rip` was `0x555555562be3` and is now `0x555555562be6`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 337, line 87: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x555555562be6 <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x5555556e2082
0x5555556e2082:    0x07
(gdb) stepi
(gdb) info registers
  rax 0x48               72                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x7                7                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2081     93824993861761         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x6                6                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2082
0x5555556e2082:    0x07
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2081`. It calculates `r12+0x1` and gets `0x5555556e2082`. That is the place that we call `Cube_Edges+13`. It takes the small number `7` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `7`.
- **Registers:**  `r10` was `0x48` and is now `0x7`. `rip` was `0x555555562be6` and is now `0x555555562bec`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2082` (`Cube_Edges+13`): `07`. The lowest byte stands first. Reading does not change them.

#### Step 102 of 337, line 88: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562bec <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x48               72                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x54               84                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2081     93824993861761         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x6                6                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 7 × 12 = 84. The result goes into `r10d`.
- **Registers:**  `r10` was `0x7` and is now `0x54`. `rip` was `0x555555562bec` and is now `0x555555562bf0`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 337, line 89: `lea rdi, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <Draw_Edges.Draw_Edges_Next+18>:    lea    rdi,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x48               72                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x54               84                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2081     93824993861761         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x6                6                      fs     0x0                0
* rdi 0x5555556e205d     93824993861725         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf4     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `rax` holds 72 (in hex `0x48`). The result `0x5555556e205d` goes into `rdi`. This is the address of `Cube_Corners+72`.
- **Registers:**  `rdi` was `0x555558043440` and is now `0x5555556e205d`. `rip` was `0x555555562bf0` and is now `0x555555562bf4`. The instruction is 4 bytes long (`48 8d 3c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 337, line 90: `lea rsi, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Draw_Edges.Draw_Edges_Next+22>:    lea    rsi,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x48               72                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x54               84                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2081     93824993861761         es     0x0                0
* rsi 0x5555556e2069     93824993861737         r13 0x6                6                      fs     0x0                0
  rdi 0x5555556e205d     93824993861725         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `r10` holds 84 (in hex `0x54`). The result `0x5555556e2069` goes into `rsi`. This is the address of `Cube_Corners+84`.
- **Registers:**  `rsi` was `0x555558043440` and is now `0x5555556e2069`. `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`4a 8d 34 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 337, line 91: `mov edx, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Draw_Edges.Draw_Edges_Next+26>:    mov    edx,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x48               72                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x54               84                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0xff88ff39         4287168313             r12 0x5555556e2081     93824993861761         es     0x0                0
  rsi 0x5555556e2069     93824993861737         r13 0x6                6                      fs     0x0                0
  rdi 0x5555556e205d     93824993861725         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bfd     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It puts the number `0xff88ff39` into `edx`. That fills 4 bytes. Before, `edx` held `0x55905ee8`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905ee8` and is now `0xff88ff39`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`ba 39 ff 88 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 337, line 92: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Draw_Edges.Draw_Edges_Next+31>:    call   0x555555565daf <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x54               84                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0x555555905ee8     93824996105960         r12 0x5555556e2081     93824993861761         es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x6                6                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c02     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe90f, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe90f, 0x0}, v16_int8 = {0xf, 0xe9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe90f, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe90f, 0x0}, uint128 = 0xbf7fe90f}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4322, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4322, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43220000, 0x0, 0x0, 0x0}, v2_double = {0x43220000, 0x0}, v16_int8 = {0x0, 0x0, 0x22, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4322, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43220000, 0x0, 0x0, 0x0}, v2_int64 = {0x43220000, 0x0}, uint128 = 0x43220000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fec56, 0x0, 0x0, 0x0}, v2_double = {0xbf7fec56, 0x0}, v16_int8 = {0x56, 0xec, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fec56, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fec56, 0x0}, uint128 = 0xbf7fec56}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xf213, 0x3f98, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf213, 0x3f98, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f98f213, 0x0, 0x0, 0x0}, v2_double = {0x3f98f213, 0x0}, v16_int8 = {0x13, 0xf2, 0x98, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf213, 0x3f98, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f98f213, 0x0, 0x0, 0x0}, v2_int64 = {0x3f98f213, 0x0}, uint128 = 0x3f98f213}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x647a, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x647a, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4306647a, 0x0, 0x0, 0x0}, v2_double = {0x4306647a, 0x0}, v16_int8 = {0x7a, 0x64, 0x6, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x647a, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4306647a, 0x0, 0x0, 0x0}, v2_int64 = {0x4306647a, 0x0}, uint128 = 0x4306647a}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa5f6, 0x41a5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa5f6, 0x41a5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41a5a5f6, 0x0, 0x0, 0x0}, v2_double = {0x41a5a5f6, 0x0}, v16_int8 = {0xf6, 0xa5, 0xa5, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0xa5f6, 0x41a5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41a5a5f6, 0x0, 0x0, 0x0}, v2_int64 = {0x41a5a5f6, 0x0}, uint128 = 0x41a5a5f6}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x48` and is now `0x555555905ee8`. `rdx` was `0xff88ff39` and is now `0x555555905ee8`. `rsi` was `0x5555556e2069` and is now `0x555558043440`. `rdi` was `0x5555556e205d` and is now `0x555558043440`. `rip` was `0x555555562bfd` and is now `0x555555562c02`. The instruction is 5 bytes long (`e8 ad 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 337, line 93: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x555555562c02 <Draw_Edges.Draw_Edges_Next+36>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x54               84                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960       * r12 0x5555556e2083     93824993861763         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x6                6                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c06     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r12` held `0x5555556e2081`. The processor calculates 0x5555556e2081 + 2 = 0x5555556e2083 and puts the result into `r12`.
- **Registers:**  `r12` was `0x5555556e2081` and is now `0x5555556e2083`. `rip` was `0x555555562c02` and is now `0x555555562c06`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 337, line 94: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Edges.Draw_Edges_Next+40>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x54               84                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2083     93824993861763         es     0x0                0
  rsi 0x555558043440     93825037251648       * r13 0x5                5                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r13d` held `6`. `dec` subtracts 1, and now it holds `5`.
- **Registers:**  `r13` was `0x6` and is now `0x5`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 337, line 95: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c09 <Draw_Edges.Draw_Edges_Next+43>:    jne    0x555555562bde <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x54               84                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2083     93824993861763         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x5                5                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bde     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562bde`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 337, line 85: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bde <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x5555556e2083
0x5555556e2083:    0x07
(gdb) stepi
(gdb) info registers
* rax 0x7                7                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x54               84                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2083     93824993861763         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x5                5                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2083
0x5555556e2083:    0x07
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2083`. That is the address: `0x5555556e2083`. That is the place that we call `Cube_Edges+14`. It takes the small number `7` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `7`.
- **Registers:**  `rax` was `0x555555905ee8` and is now `0x7`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2083` (`Cube_Edges+14`): `07`. The lowest byte stands first. Reading does not change them.

#### Step 111 of 337, line 86: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562be3 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x54               84                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x54               84                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2083     93824993861763         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x5                5                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be6     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 7 × 12 = 84. The result goes into `eax`.
- **Registers:**  `rax` was `0x7` and is now `0x54`. `rip` was `0x555555562be3` and is now `0x555555562be6`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 337, line 87: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x555555562be6 <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x5555556e2084
0x5555556e2084:    0x04
(gdb) stepi
(gdb) info registers
  rax 0x54               84                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x4                4                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2083     93824993861763         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x5                5                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2084
0x5555556e2084:    0x04
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2083`. It calculates `r12+0x1` and gets `0x5555556e2084`. That is the place that we call `Cube_Edges+15`. It takes the small number `4` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `4`.
- **Registers:**  `r10` was `0x54` and is now `0x4`. `rip` was `0x555555562be6` and is now `0x555555562bec`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2084` (`Cube_Edges+15`): `04`. The lowest byte stands first. Reading does not change them.

#### Step 113 of 337, line 88: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562bec <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x54               84                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2083     93824993861763         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x5                5                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 4 × 12 = 48. The result goes into `r10d`.
- **Registers:**  `r10` was `0x4` and is now `0x30`. `rip` was `0x555555562bec` and is now `0x555555562bf0`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 337, line 89: `lea rdi, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <Draw_Edges.Draw_Edges_Next+18>:    lea    rdi,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x54               84                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2083     93824993861763         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x5                5                      fs     0x0                0
* rdi 0x5555556e2069     93824993861737         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf4     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `rax` holds 84 (in hex `0x54`). The result `0x5555556e2069` goes into `rdi`. This is the address of `Cube_Corners+84`.
- **Registers:**  `rdi` was `0x555558043440` and is now `0x5555556e2069`. `rip` was `0x555555562bf0` and is now `0x555555562bf4`. The instruction is 4 bytes long (`48 8d 3c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 337, line 90: `lea rsi, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Draw_Edges.Draw_Edges_Next+22>:    lea    rsi,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x54               84                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2083     93824993861763         es     0x0                0
* rsi 0x5555556e2045     93824993861701         r13 0x5                5                      fs     0x0                0
  rdi 0x5555556e2069     93824993861737         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `r10` holds 48 (in hex `0x30`). The result `0x5555556e2045` goes into `rsi`. This is the address of `Cube_Corners+48`.
- **Registers:**  `rsi` was `0x555558043440` and is now `0x5555556e2045`. `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`4a 8d 34 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 337, line 91: `mov edx, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Draw_Edges.Draw_Edges_Next+26>:    mov    edx,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x54               84                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0xff88ff39         4287168313             r12 0x5555556e2083     93824993861763         es     0x0                0
  rsi 0x5555556e2045     93824993861701         r13 0x5                5                      fs     0x0                0
  rdi 0x5555556e2069     93824993861737         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bfd     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It puts the number `0xff88ff39` into `edx`. That fills 4 bytes. Before, `edx` held `0x55905ee8`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905ee8` and is now `0xff88ff39`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`ba 39 ff 88 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 337, line 92: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Draw_Edges.Draw_Edges_Next+31>:    call   0x555555565daf <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0x555555905ee8     93824996105960         r12 0x5555556e2083     93824993861763         es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x5                5                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c02     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe5c8, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe5c8, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe5c8, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe5c8, 0x0}, v16_int8 = {0xc8, 0xe5, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe5c8, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe5c8, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe5c8, 0x0}, uint128 = 0xbf7fe5c8}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe90f, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe90f, 0x0}, v16_int8 = {0xf, 0xe9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe90f, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe90f, 0x0}, uint128 = 0xbf7fe90f}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x9de6, 0x3feb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9de6, 0x3feb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3feb9de6, 0x0, 0x0, 0x0}, v2_double = {0x3feb9de6, 0x0}, v16_int8 = {0xe6, 0x9d, 0xeb, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x9de6, 0x3feb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3feb9de6, 0x0, 0x0, 0x0}, v2_int64 = {0x3feb9de6, 0x0}, uint128 = 0x3feb9de6}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xe29f, 0x4321, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe29f, 0x4321, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4321e29f, 0x0, 0x0, 0x0}, v2_double = {0x4321e29f, 0x0}, v16_int8 = {0x9f, 0xe2, 0x21, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xe29f, 0x4321, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4321e29f, 0x0, 0x0, 0x0}, v2_int64 = {0x4321e29f, 0x0}, uint128 = 0x4321e29f}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x42b4, 0x41a3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x42b4, 0x41a3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41a342b4, 0x0, 0x0, 0x0}, v2_double = {0x41a342b4, 0x0}, v16_int8 = {0xb4, 0x42, 0xa3, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x42b4, 0x41a3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41a342b4, 0x0, 0x0, 0x0}, v2_int64 = {0x41a342b4, 0x0}, uint128 = 0x41a342b4}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x54` and is now `0x555555905ee8`. `rdx` was `0xff88ff39` and is now `0x555555905ee8`. `rsi` was `0x5555556e2045` and is now `0x555558043440`. `rdi` was `0x5555556e2069` and is now `0x555558043440`. `rip` was `0x555555562bfd` and is now `0x555555562c02`. The instruction is 5 bytes long (`e8 ad 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 118 of 337, line 93: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x555555562c02 <Draw_Edges.Draw_Edges_Next+36>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960       * r12 0x5555556e2085     93824993861765         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x5                5                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c06     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r12` held `0x5555556e2083`. The processor calculates 0x5555556e2083 + 2 = 0x5555556e2085 and puts the result into `r12`.
- **Registers:**  `r12` was `0x5555556e2083` and is now `0x5555556e2085`. `rip` was `0x555555562c02` and is now `0x555555562c06`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 337, line 94: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Edges.Draw_Edges_Next+40>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2085     93824993861765         es     0x0                0
  rsi 0x555558043440     93825037251648       * r13 0x4                4                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r13d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r13` was `0x5` and is now `0x4`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 337, line 95: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c09 <Draw_Edges.Draw_Edges_Next+43>:    jne    0x555555562bde <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2085     93824993861765         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x4                4                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bde     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562bde`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 337, line 85: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bde <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x5555556e2085
0x5555556e2085:    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2085     93824993861765         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x4                4                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2085
0x5555556e2085:    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2085`. That is the address: `0x5555556e2085`. That is the place that we call `Cube_Edges+16`. It takes the small number `0` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rax` was `0x555555905ee8` and is now `0x0`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2085` (`Cube_Edges+16`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 122 of 337, line 86: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562be3 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2085     93824993861765         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x4                4                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be6     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 0 × 12 = 0. The result goes into `eax`.
- **Registers:**  `rip` was `0x555555562be3` and is now `0x555555562be6`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 337, line 87: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x555555562be6 <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x5555556e2086
0x5555556e2086:    0x04
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x4                4                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2085     93824993861765         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x4                4                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2086
0x5555556e2086:    0x04
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2085`. It calculates `r12+0x1` and gets `0x5555556e2086`. That is the place that we call `Cube_Edges+17`. It takes the small number `4` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `4`.
- **Registers:**  `r10` was `0x30` and is now `0x4`. `rip` was `0x555555562be6` and is now `0x555555562bec`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2086` (`Cube_Edges+17`): `04`. The lowest byte stands first. Reading does not change them.

#### Step 124 of 337, line 88: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562bec <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2085     93824993861765         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x4                4                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 4 × 12 = 48. The result goes into `r10d`.
- **Registers:**  `r10` was `0x4` and is now `0x30`. `rip` was `0x555555562bec` and is now `0x555555562bf0`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 337, line 89: `lea rdi, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <Draw_Edges.Draw_Edges_Next+18>:    lea    rdi,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2085     93824993861765         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x4                4                      fs     0x0                0
* rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf4     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `rax` holds `0`. The result `0x5555556e2015` goes into `rdi`. This is the address of `Cube_Corners`.
- **Registers:**  `rdi` was `0x555558043440` and is now `0x5555556e2015`. `rip` was `0x555555562bf0` and is now `0x555555562bf4`. The instruction is 4 bytes long (`48 8d 3c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 337, line 90: `lea rsi, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Draw_Edges.Draw_Edges_Next+22>:    lea    rsi,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2085     93824993861765         es     0x0                0
* rsi 0x5555556e2045     93824993861701         r13 0x4                4                      fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `r10` holds 48 (in hex `0x30`). The result `0x5555556e2045` goes into `rsi`. This is the address of `Cube_Corners+48`.
- **Registers:**  `rsi` was `0x555558043440` and is now `0x5555556e2045`. `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`4a 8d 34 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 337, line 91: `mov edx, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Draw_Edges.Draw_Edges_Next+26>:    mov    edx,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0xff88ff39         4287168313             r12 0x5555556e2085     93824993861765         es     0x0                0
  rsi 0x5555556e2045     93824993861701         r13 0x4                4                      fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bfd     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It puts the number `0xff88ff39` into `edx`. That fills 4 bytes. Before, `edx` held `0x55905ee8`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905ee8` and is now `0xff88ff39`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`ba 39 ff 88 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 337, line 92: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Draw_Edges.Draw_Edges_Next+31>:    call   0x555555565daf <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0x555555905ee8     93824996105960         r12 0x5555556e2085     93824993861765         es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x4                4                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c02     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe281, 0x0}, v16_int8 = {0x81, 0xe2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe281, 0x0}, uint128 = 0xbf7fe281}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe5c8, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe5c8, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe5c8, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe5c8, 0x0}, v16_int8 = {0xc8, 0xe5, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe5c8, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe5c8, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe5c8, 0x0}, uint128 = 0xbf7fe5c8}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc5a931, 0x0, 0x0, 0x0}, v2_double = {0x3fc5a931, 0x0}, v16_int8 = {0x31, 0xa9, 0xc5, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc5a931, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc5a931, 0x0}, uint128 = 0x3fc5a931}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x439ccc47, 0x0, 0x0, 0x0}, v2_double = {0x439ccc47, 0x0}, v16_int8 = {0x47, 0xcc, 0x9c, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x439ccc47, 0x0, 0x0, 0x0}, v2_int64 = {0x439ccc47, 0x0}, uint128 = 0x439ccc47}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ee8`. `rdx` was `0xff88ff39` and is now `0x555555905ee8`. `rsi` was `0x5555556e2045` and is now `0x555558043440`. `rdi` was `0x5555556e2015` and is now `0x555558043440`. `rip` was `0x555555562bfd` and is now `0x555555562c02`. The instruction is 5 bytes long (`e8 ad 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 129 of 337, line 93: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x555555562c02 <Draw_Edges.Draw_Edges_Next+36>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960       * r12 0x5555556e2087     93824993861767         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x4                4                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c06     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r12` held `0x5555556e2085`. The processor calculates 0x5555556e2085 + 2 = 0x5555556e2087 and puts the result into `r12`.
- **Registers:**  `r12` was `0x5555556e2085` and is now `0x5555556e2087`. `rip` was `0x555555562c02` and is now `0x555555562c06`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 337, line 94: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Edges.Draw_Edges_Next+40>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2087     93824993861767         es     0x0                0
  rsi 0x555558043440     93825037251648       * r13 0x3                3                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r13d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r13` was `0x4` and is now `0x3`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 131 of 337, line 95: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c09 <Draw_Edges.Draw_Edges_Next+43>:    jne    0x555555562bde <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2087     93824993861767         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x3                3                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bde     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562bde`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 337, line 85: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bde <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x5555556e2087
0x5555556e2087:    0x01
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2087     93824993861767         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x3                3                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2087
0x5555556e2087:    0x01
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2087`. That is the address: `0x5555556e2087`. That is the place that we call `Cube_Edges+18`. It takes the small number `1` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rax` was `0x555555905ee8` and is now `0x1`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2087` (`Cube_Edges+18`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 133 of 337, line 86: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562be3 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x30               48                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2087     93824993861767         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x3                3                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be6     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 1 × 12 = 12. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rip` was `0x555555562be3` and is now `0x555555562be6`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 337, line 87: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x555555562be6 <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x5555556e2088
0x5555556e2088:    0x05
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x5                5                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2087     93824993861767         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x3                3                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2088
0x5555556e2088:    0x05
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2087`. It calculates `r12+0x1` and gets `0x5555556e2088`. That is the place that we call `Cube_Edges+19`. It takes the small number `5` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `5`.
- **Registers:**  `r10` was `0x30` and is now `0x5`. `rip` was `0x555555562be6` and is now `0x555555562bec`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2088` (`Cube_Edges+19`): `05`. The lowest byte stands first. Reading does not change them.

#### Step 135 of 337, line 88: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562bec <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2087     93824993861767         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x3                3                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 5 × 12 = 60. The result goes into `r10d`.
- **Registers:**  `r10` was `0x5` and is now `0x3c`. `rip` was `0x555555562bec` and is now `0x555555562bf0`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 337, line 89: `lea rdi, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <Draw_Edges.Draw_Edges_Next+18>:    lea    rdi,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2087     93824993861767         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x3                3                      fs     0x0                0
* rdi 0x5555556e2021     93824993861665         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf4     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `rax` holds 12 (in hex `0xc`). The result `0x5555556e2021` goes into `rdi`. This is the address of `Cube_Corners+12`.
- **Registers:**  `rdi` was `0x555558043440` and is now `0x5555556e2021`. `rip` was `0x555555562bf0` and is now `0x555555562bf4`. The instruction is 4 bytes long (`48 8d 3c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 337, line 90: `lea rsi, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Draw_Edges.Draw_Edges_Next+22>:    lea    rsi,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2087     93824993861767         es     0x0                0
* rsi 0x5555556e2051     93824993861713         r13 0x3                3                      fs     0x0                0
  rdi 0x5555556e2021     93824993861665         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `r10` holds 60 (in hex `0x3c`). The result `0x5555556e2051` goes into `rsi`. This is the address of `Cube_Corners+60`.
- **Registers:**  `rsi` was `0x555558043440` and is now `0x5555556e2051`. `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`4a 8d 34 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 337, line 91: `mov edx, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Draw_Edges.Draw_Edges_Next+26>:    mov    edx,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0xff88ff39         4287168313             r12 0x5555556e2087     93824993861767         es     0x0                0
  rsi 0x5555556e2051     93824993861713         r13 0x3                3                      fs     0x0                0
  rdi 0x5555556e2021     93824993861665         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bfd     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It puts the number `0xff88ff39` into `edx`. That fills 4 bytes. Before, `edx` held `0x55905ee8`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905ee8` and is now `0xff88ff39`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`ba 39 ff 88 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 337, line 92: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Draw_Edges.Draw_Edges_Next+31>:    call   0x555555565daf <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0x555555905ee8     93824996105960         r12 0x5555556e2087     93824993861767         es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x3                3                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c02     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xdf3a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xdf3a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fdf3a, 0x0, 0x0, 0x0}, v2_double = {0xbf7fdf3a, 0x0}, v16_int8 = {0x3a, 0xdf, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xdf3a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fdf3a, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fdf3a, 0x0}, uint128 = 0xbf7fdf3a}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43070000, 0x0, 0x0, 0x0}, v2_double = {0x43070000, 0x0}, v16_int8 = {0x0, 0x0, 0x7, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43070000, 0x0, 0x0, 0x0}, v2_int64 = {0x43070000, 0x0}, uint128 = 0x43070000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe281, 0x0}, v16_int8 = {0x81, 0xe2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe281, 0x0}, uint128 = 0xbf7fe281}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f87fe7a, 0x0, 0x0, 0x0}, v2_double = {0x3f87fe7a, 0x0}, v16_int8 = {0x7a, 0xfe, 0x87, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f87fe7a, 0x0, 0x0, 0x0}, v2_int64 = {0x3f87fe7a, 0x0}, uint128 = 0x3f87fe7a}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4371d1b2, 0x0, 0x0, 0x0}, v2_double = {0x4371d1b2, 0x0}, v16_int8 = {0xb2, 0xd1, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4371d1b2, 0x0, 0x0, 0x0}, v2_int64 = {0x4371d1b2, 0x0}, uint128 = 0x4371d1b2}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6f00, 0x425a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6f00, 0x425a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x425a6f00, 0x0, 0x0, 0x0}, v2_double = {0x425a6f00, 0x0}, v16_int8 = {0x0, 0x6f, 0x5a, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6f00, 0x425a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x425a6f00, 0x0, 0x0, 0x0}, v2_int64 = {0x425a6f00, 0x0}, uint128 = 0x425a6f00}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc` and is now `0x555555905ee8`. `rdx` was `0xff88ff39` and is now `0x555555905ee8`. `rsi` was `0x5555556e2051` and is now `0x555558043440`. `rdi` was `0x5555556e2021` and is now `0x555558043440`. `rip` was `0x555555562bfd` and is now `0x555555562c02`. The instruction is 5 bytes long (`e8 ad 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 140 of 337, line 93: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x555555562c02 <Draw_Edges.Draw_Edges_Next+36>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960       * r12 0x5555556e2089     93824993861769         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x3                3                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c06     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r12` held `0x5555556e2087`. The processor calculates 0x5555556e2087 + 2 = 0x5555556e2089 and puts the result into `r12`.
- **Registers:**  `r12` was `0x5555556e2087` and is now `0x5555556e2089`. `rip` was `0x555555562c02` and is now `0x555555562c06`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 337, line 94: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Edges.Draw_Edges_Next+40>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2089     93824993861769         es     0x0                0
  rsi 0x555558043440     93825037251648       * r13 0x2                2                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r13d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r13` was `0x3` and is now `0x2`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 337, line 95: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c09 <Draw_Edges.Draw_Edges_Next+43>:    jne    0x555555562bde <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2089     93824993861769         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x2                2                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bde     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562bde`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 337, line 85: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bde <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x5555556e2089
0x5555556e2089:    0x02
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2089     93824993861769         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x2                2                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2089
0x5555556e2089:    0x02
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2089`. That is the address: `0x5555556e2089`. That is the place that we call `Cube_Edges+20`. It takes the small number `2` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `rax` was `0x555555905ee8` and is now `0x2`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2089` (`Cube_Edges+20`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 144 of 337, line 86: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562be3 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x3c               60                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2089     93824993861769         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x2                2                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be6     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 2 × 12 = 24. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0x18`. `rip` was `0x555555562be3` and is now `0x555555562be6`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 145 of 337, line 87: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x555555562be6 <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x5555556e208a
0x5555556e208a:    0x06
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x6                6                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2089     93824993861769         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x2                2                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e208a
0x5555556e208a:    0x06
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2089`. It calculates `r12+0x1` and gets `0x5555556e208a`. That is the place that we call `Cube_Edges+21`. It takes the small number `6` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `6`.
- **Registers:**  `r10` was `0x3c` and is now `0x6`. `rip` was `0x555555562be6` and is now `0x555555562bec`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e208a` (`Cube_Edges+21`): `06`. The lowest byte stands first. Reading does not change them.

#### Step 146 of 337, line 88: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562bec <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2089     93824993861769         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x2                2                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 6 × 12 = 72. The result goes into `r10d`.
- **Registers:**  `r10` was `0x6` and is now `0x48`. `rip` was `0x555555562bec` and is now `0x555555562bf0`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 337, line 89: `lea rdi, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <Draw_Edges.Draw_Edges_Next+18>:    lea    rdi,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2089     93824993861769         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x2                2                      fs     0x0                0
* rdi 0x5555556e202d     93824993861677         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf4     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `rax` holds 24 (in hex `0x18`). The result `0x5555556e202d` goes into `rdi`. This is the address of `Cube_Corners+24`.
- **Registers:**  `rdi` was `0x555558043440` and is now `0x5555556e202d`. `rip` was `0x555555562bf0` and is now `0x555555562bf4`. The instruction is 4 bytes long (`48 8d 3c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 337, line 90: `lea rsi, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Draw_Edges.Draw_Edges_Next+22>:    lea    rsi,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2089     93824993861769         es     0x0                0
* rsi 0x5555556e205d     93824993861725         r13 0x2                2                      fs     0x0                0
  rdi 0x5555556e202d     93824993861677         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `r10` holds 72 (in hex `0x48`). The result `0x5555556e205d` goes into `rsi`. This is the address of `Cube_Corners+72`.
- **Registers:**  `rsi` was `0x555558043440` and is now `0x5555556e205d`. `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`4a 8d 34 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 149 of 337, line 91: `mov edx, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Draw_Edges.Draw_Edges_Next+26>:    mov    edx,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0xff88ff39         4287168313             r12 0x5555556e2089     93824993861769         es     0x0                0
  rsi 0x5555556e205d     93824993861725         r13 0x2                2                      fs     0x0                0
  rdi 0x5555556e202d     93824993861677         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bfd     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It puts the number `0xff88ff39` into `edx`. That fills 4 bytes. Before, `edx` held `0x55905ee8`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905ee8` and is now `0xff88ff39`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`ba 39 ff 88 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 337, line 92: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Draw_Edges.Draw_Edges_Next+31>:    call   0x555555565daf <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x48               72                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0x555555905ee8     93824996105960         r12 0x5555556e2089     93824993861769         es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x2                2                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c02     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xdbf3, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xdbf3, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fdbf3, 0x0, 0x0, 0x0}, v2_double = {0xbf7fdbf3, 0x0}, v16_int8 = {0xf3, 0xdb, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xdbf3, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fdbf3, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fdbf3, 0x0}, uint128 = 0xbf7fdbf3}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43060000, 0x0, 0x0, 0x0}, v2_double = {0x43060000, 0x0}, v16_int8 = {0x0, 0x0, 0x6, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43060000, 0x0, 0x0, 0x0}, v2_int64 = {0x43060000, 0x0}, uint128 = 0x43060000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xdf3a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xdf3a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fdf3a, 0x0, 0x0, 0x0}, v2_double = {0xbf7fdf3a, 0x0}, v16_int8 = {0x3a, 0xdf, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xdf3a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fdf3a, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fdf3a, 0x0}, uint128 = 0xbf7fdf3a}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f879ff3, 0x0, 0x0, 0x0}, v2_double = {0x3f879ff3, 0x0}, v16_int8 = {0xf3, 0x9f, 0x87, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f879ff3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f879ff3, 0x0}, uint128 = 0x3f879ff3}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x437163ab, 0x0, 0x0, 0x0}, v2_double = {0x437163ab, 0x0}, v16_int8 = {0xab, 0x63, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x437163ab, 0x0, 0x0, 0x0}, v2_int64 = {0x437163ab, 0x0}, uint128 = 0x437163ab}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa0a0, 0x425b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa0a0, 0x425b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x425ba0a0, 0x0, 0x0, 0x0}, v2_double = {0x425ba0a0, 0x0}, v16_int8 = {0xa0, 0xa0, 0x5b, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xa0a0, 0x425b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x425ba0a0, 0x0, 0x0, 0x0}, v2_int64 = {0x425ba0a0, 0x0}, uint128 = 0x425ba0a0}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x18` and is now `0x555555905ee8`. `rdx` was `0xff88ff39` and is now `0x555555905ee8`. `rsi` was `0x5555556e205d` and is now `0x555558043440`. `rdi` was `0x5555556e202d` and is now `0x555558043440`. `rip` was `0x555555562bfd` and is now `0x555555562c02`. The instruction is 5 bytes long (`e8 ad 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

---

## `house.asm`: the source code

```nasm
;
; FILE: house.asm
;
; DESCRIPTION:
; Solution: a house made of 10 corners and 17 edges.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Cosine                                                   ; calculates the cosine of an angle
extern Draw_Edge                                                ; draws a line between two places
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern Eye_Tilt                                                 ; how far the player looks up
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle
extern Step                                                     ; seconds since the last picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "House", 0                                          ; title of the window
House_Corners:
  dd        -50.0, -50.0, -50.0                                 ; corner 0, below
  dd        50.0, -50.0, -50.0                                  ; corner 1, below
  dd        50.0, 50.0, -50.0                                   ; corner 2, below
  dd        -50.0, 50.0, -50.0                                  ; corner 3, below
  dd        -50.0, -50.0, 50.0                                  ; corner 4, above
  dd        50.0, -50.0, 50.0                                   ; corner 5, above
  dd        50.0, 50.0, 50.0                                    ; corner 6, above
  dd        -50.0, 50.0, 50.0                                   ; corner 7, above
  dd        -50.0, 0.0, 90.0                                    ; corner 8, end of the roof
  dd        50.0, 0.0, 90.0                                     ; corner 9, end of the roof
House_Edges:
  db        0, 1, 1, 2, 2, 3, 3, 0                              ; the lower square
  db        4, 5, 5, 6, 6, 7, 7, 4                              ; the upper square
  db        0, 4, 1, 5, 2, 6, 3, 7                              ; four edges between them
  db        8, 9, 4, 8, 7, 8, 5, 9, 6, 9                        ; the roof
Turn_Speed:
  dd        30.0                                                ; degrees in one second
Away:
  dd        -220.0                                              ; the eye is behind the middle
High:
  dd        90.0                                                ; height of the eye
Down:
  dd        -20.0                                               ; it looks down a little

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a body made of edges.
;
; @details An edge is a pair of numbers, one for each corner.
;
; @param   rdi  address of the corners
; @param   rsi  address of the edges
; @param   edx  number of edges
; @retval  None
;
Draw_Edges:
.Draw_Edges_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  mov       rbx, rdi                                            ; keep the corners
  mov       r12, rsi                                            ; keep the edges
  mov       r13d, edx                                           ; keep their number
.Draw_Edges_Next:
  movzx     eax, byte [r12]                                     ; load the first corner
  imul      eax, eax, 12                                        ; 12 bytes for each corner
  movzx     r10d, byte [r12+1]                                  ; load the second corner
  imul      r10d, r10d, 12                                      ; 12 bytes for each corner
  lea       rdi, [rbx+rax]                                      ; address of the first corner
  lea       rsi, [rbx+r10]                                      ; address of the second corner
  mov       edx, GREEN                                          ; load the color
  call      Draw_Edge                                           ; draw the edge
  add       r12, 2                                              ; go to the next edge
  dec       r13d                                                ; one less to do
  jnz       .Draw_Edges_Next                                    ; repeat for all
.Draw_Edges_Pop_Registers:
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Walks around a house.
;
; @details Only the two tables are new.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  mov       eax, [High]                                         ; load the height
  mov       [Eye+8], eax                                        ; the eye is there
  mov       eax, [Down]                                         ; load the tilt
  mov       [Eye_Tilt], eax                                     ; the eye looks down
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  movss     xmm0, [Step]                                        ; load the time of the picture
  mulss     xmm0, [Turn_Speed]                                  ; degrees in this time
  addss     xmm0, [Eye_Angle]                                   ; add the old angle
  movss     [Eye_Angle], xmm0                                   ; store it
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Away]                                        ; so far from the middle
  movss     [Eye], xmm0                                         ; X of the eye
  movss     xmm0, [Eye_Angle]                                   ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Away]                                        ; so far from the middle
  movss     [Eye+4], xmm0                                       ; Y of the eye
  call      Set_View                                            ; make the three arrows
  lea       rdi, [House_Corners]                                ; load the corners
  lea       rsi, [House_Edges]                                  ; load the edges
  mov       edx, 17                                             ; load the number of edges
  call      Draw_Edges                                          ; draw them
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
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
| 14       | `%include "engine.inc"`                                   | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Close_Screen`                                     | `Close_Screen` is not in this file. The linker finds it in another file. |
| 17       | `extern Cosine`                                           | `Cosine` is not in this file. The linker finds it in another file. |
| 18       | `extern Draw_Edge`                                        | `Draw_Edge` is not in this file. The linker finds it in another file. |
| 19       | `extern Eye`                                              | `Eye` is not in this file. The linker finds it in a library. |
| 20       | `extern Eye_Angle`                                        | `Eye_Angle` is not in this file. The linker finds it in a library. |
| 21       | `extern Eye_Tilt`                                         | `Eye_Tilt` is not in this file. The linker finds it in a library. |
| 22       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 23       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 24       | `extern Set_View`                                         | `Set_View` is not in this file. The linker finds it in another file. |
| 25       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 26       | `extern Sine`                                             | `Sine` is not in this file. The linker finds it in another file. |
| 27       | `extern Step`                                             | `Step` is not in this file. The linker finds it in a library. |
| 29       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 35       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 36       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 37       | `db "House", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `House_Corners:`                                          | A name for the memory that follows. In the code, `House_Corners` is the address of its first byte, and `[House_Corners]` is what lies there. |
| 39       | `dd -50.0, -50.0, -50.0`                                  | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 40       | `dd 50.0, -50.0, -50.0`                                   | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 41       | `dd 50.0, 50.0, -50.0`                                    | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `dd -50.0, 50.0, -50.0`                                   | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 43       | `dd -50.0, -50.0, 50.0`                                   | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 44       | `dd 50.0, -50.0, 50.0`                                    | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 45       | `dd 50.0, 50.0, 50.0`                                     | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 46       | `dd -50.0, 50.0, 50.0`                                    | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 47       | `dd -50.0, 0.0, 90.0`                                     | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 48       | `dd 50.0, 0.0, 90.0`                                      | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 49       | `House_Edges:`                                            | A name for the memory that follows. In the code, `House_Edges` is the address of its first byte, and `[House_Edges]` is what lies there. |
| 50       | `db 0, 1, 1, 2, 2, 3, 3, 0`                               | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 51       | `db 4, 5, 5, 6, 6, 7, 7, 4`                               | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 52       | `db 0, 4, 1, 5, 2, 6, 3, 7`                               | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 53       | `db 8, 9, 4, 8, 7, 8, 5, 9, 6, 9`                         | It writes 10 numbers into memory. `db` means 1 byte for each number. |
| 54       | `Turn_Speed:`                                             | A name for the memory that follows. In the code, `Turn_Speed` is the address of its first byte, and `[Turn_Speed]` is what lies there. |
| 55       | `dd 30.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 56       | `Away:`                                                   | A name for the memory that follows. In the code, `Away` is the address of its first byte, and `[Away]` is what lies there. |
| 57       | `dd -220.0`                                               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 58       | `High:`                                                   | A name for the memory that follows. In the code, `High` is the address of its first byte, and `[High]` is what lies there. |
| 59       | `dd 90.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 60       | `Down:`                                                   | A name for the memory that follows. In the code, `Down` is the address of its first byte, and `[Down]` is what lies there. |
| 61       | `dd -20.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 67       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 79       | `Draw_Edges:`                                             | The function `Draw_Edges` begins here. What it does: Draws a body made of edges. |
| 80       | `.Draw_Edges_Push_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Edges_Push_Registers`. |
| 81       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 82       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 83       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 84       | `mov rbx, rdi`                                            | It copies the number in `rdi` into `rbx`. `rdi` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 85       | `mov r12, rsi`                                            | It copies the number in `rsi` into `r12`. `rsi` keeps its number, the old number in `r12` is gone. No flag changes. |
| 86       | `mov r13d, edx`                                           | It copies the number in `edx` into `r13d`. `edx` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 87       | `.Draw_Edges_Next:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Edges_Next`. |
| 88       | `movzx eax, byte [r12]`                                   | It copies the number in memory at the address in `r12` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 89       | `imul eax, eax, 12`                                       | It multiplies the number in `eax` by 12 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 90       | `movzx r10d, byte [r12+1]`                                | It copies the number in memory at the address in `r12` plus 1 (1 byte) into the larger register `r10d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 91       | `imul r10d, r10d, 12`                                     | It multiplies the number in `r10d` by 12 and puts the product into `r10d`. Writing to `r10d` sets the upper half of `r10` to 0. CF and OF become 1 if the product does not fit. |
| 92       | `lea rdi, [rbx+rax]`                                      | It works out the address in `rbx` plus `rax` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `lea rsi, [rbx+r10]`                                      | It works out the address in `rbx` plus `r10` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 94       | `mov edx, GREEN`                                          | It puts the number `GREEN` (that is 0xFF88FF39) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 95       | `call Draw_Edge`                                          | It calls the function `Draw_Edge`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Edge`. When `Draw_Edge` is done, its `ret` comes back to the next line. What `Draw_Edge` does: Draws a line between two places. |
| 96       | `add r12, 2`                                              | It adds the number 2 to `r12` (8 bytes). The sum stays in `r12`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 97       | `dec r13d`                                                | It subtracts 1 from `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 98       | `jnz .Draw_Edges_Next`                                    | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Draw_Edges_Next`. If no, it simply goes on with the next line. |
| 99       | `.Draw_Edges_Pop_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Edges_Pop_Registers`. |
| 100      | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 101      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 102      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 103      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 113      | `main:`                                                   | The function `main` begins here. What it does: Walks around a house. |
| 114      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 115      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 116      | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 117      | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 118      | `mov eax, [High]`                                         | It goes to the memory at the place that is called `High`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 119      | `mov [Eye+8], eax`                                        | It copies the number in `eax` into the memory at the address of `Eye` plus 8 (4 bytes). The old number there is gone. No flag changes. |
| 120      | `mov eax, [Down]`                                         | It goes to the memory at the place that is called `Down`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 121      | `mov [Eye_Tilt], eax`                                     | It copies the number in `eax` into the memory at the place that is called `Eye_Tilt` (4 bytes). The old number there is gone. No flag changes. |
| 122      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 123      | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 124      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 125      | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 126      | `movss xmm0, [Step]`                                      | It reads a float (4 bytes) from the memory at the place that is called `Step` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 127      | `mulss xmm0, [Turn_Speed]`                                | It multiplies `xmm0` by the number in memory at the place that is called `Turn_Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 128      | `addss xmm0, [Eye_Angle]`                                 | It adds the number in memory at the place that is called `Eye_Angle` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 129      | `movss [Eye_Angle], xmm0`                                 | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 130      | `call Cosine`                                             | It calls the function `Cosine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Cosine`. When `Cosine` is done, its `ret` comes back to the next line. What `Cosine` does: Calculates the cosine of an angle. |
| 131      | `mulss xmm0, [Away]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Away`. These are floats. The result stays in `xmm0`. No flag changes. |
| 132      | `movss [Eye], xmm0`                                       | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye`. No flag changes. |
| 133      | `movss xmm0, [Eye_Angle]`                                 | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 134      | `call Sine`                                               | It calls the function `Sine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Sine`. When `Sine` is done, its `ret` comes back to the next line. What `Sine` does: Calculates the sine of an angle. |
| 135      | `mulss xmm0, [Away]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Away`. These are floats. The result stays in `xmm0`. No flag changes. |
| 136      | `movss [Eye+4], xmm0`                                     | It copies the float (4 bytes) in `xmm0` into the memory at the address of `Eye` plus 4. No flag changes. |
| 137      | `call Set_View`                                           | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 138      | `lea rdi, [House_Corners]`                                | It works out the address of `House_Corners` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 139      | `lea rsi, [House_Edges]`                                  | It works out the address of `House_Edges` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 140      | `mov edx, 17`                                             | It puts the number 17 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 141      | `call Draw_Edges`                                         | It calls the function `Draw_Edges`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Edges`. When `Draw_Edges` is done, its `ret` comes back to the next line. What `Draw_Edges` does: Draws a body made of edges. |
| 142      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 143      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 144      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 145      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 146      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 147      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 148      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 149      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 155      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `house` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK076
$ ../engine/build.sh house
Built: house
$ gdb -q ./house
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555562c11 in main ()
(gdb) x/i $rip
=> 0x555555562c11 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 76 house
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 447, line 115: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562c11 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe908     140737488349448        r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x7fffffffe8f8     140737488349432        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c15     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** `rsp` held `0x7fffffffe7c8`. The processor calculates 0x7fffffffe7c8 − 8 = 0x7fffffffe7c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7c8` and is now `0x7fffffffe7c0`. `rip` was `0x555555562c11` and is now `0x555555562c15`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 447, line 116: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main+4>:    lea    rdi,[rip+0x17f3f4]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe908     140737488349448        r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x7fffffffe8f8     140737488349432        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c1c     <main+11>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562c15` and is now `0x555555562c1c`. The instruction is 7 bytes long (`48 8d 3d f4 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 447, line 117: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562c1c <main+11>:    call   0x555555564eb0 <Open_Screen>
(gdb) nexti
[New LWP 99110]
[New LWP 99111]
[New LWP 99112]
[New LWP 99114]
[New LWP 99115]
[New LWP 99116]
[New LWP 99117]
[New LWP 99118]
[New LWP 99119]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe8f8     140737488349432        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c21     <main+16>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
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

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe908` and is now `0x71c18690`. `rsi` was `0x7fffffffe8f8` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x555555562c1c` and is now `0x555555562c21`. The instruction is 5 bytes long (`e8 8f 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 447, line 118: `mov eax, [High]`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main+16>:    mov    eax,DWORD PTR [rip+0x17f491]        # 0x5555556e20b8
(gdb) x/4xb 0x5555556e20b8
0x5555556e20b8:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
* rax 0x42b40000         1119092736             r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c27     <main+22>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e20b8
0x5555556e20b8:    0x00    0x00    0xb4    0x42
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e20b8`. That is the place that we call `High`. It copies 4 bytes from the memory at `[High]` into `eax`. The number is `0x42b40000`. Before, `eax` held `0xfb32555e`. That old number is gone now. The memory at `[High]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x42b40000`. `rip` was `0x555555562c21` and is now `0x555555562c27`. The instruction is 6 bytes long (`8b 05 91 f4 17 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e20b8` (`High`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a number that is `0x42b40000`.

#### Step 5 of 447, line 119: `mov [Eye+8], eax`

*the eye is there*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main+22>:    mov    DWORD PTR [rip+0x33a6ef],eax        # 0x55555589d31c
(gdb) x/4xb 0x55555589d31c
0x55555589d31c:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x42b40000         1119092736             r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c2d     <main+28>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d31c
0x55555589d31c:    0x00    0x00    0xb4    0x42
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d31c`. It copies 4 bytes from `eax` into the memory at `[Eye+8]`. The number is `0x42b40000`. Before, the memory at `[Eye+8]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c2d`. The instruction is 6 bytes long (`89 05 ef a6 33 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d31c` were `00 00 00 00` and are now `00 00 b4 42`. The lowest byte stands first. As a number that is `0x42b40000`.

#### Step 6 of 447, line 120: `mov eax, [Down]`

*load the tilt*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main+28>:    mov    eax,DWORD PTR [rip+0x17f489]        # 0x5555556e20bc
(gdb) x/4xb 0x5555556e20bc
0x5555556e20bc:    0x00    0x00    0xa0    0xc1
(gdb) stepi
(gdb) info registers
* rax 0xc1a00000         3248488448             r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c33     <main+34>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e20bc
0x5555556e20bc:    0x00    0x00    0xa0    0xc1
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e20bc`. That is the place that we call `Down`. It copies 4 bytes from the memory at `[Down]` into `eax`. The number is `0xc1a00000`. Before, `eax` held `0x42b40000`. That old number is gone now. The memory at `[Down]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x42b40000` and is now `0xc1a00000`. `rip` was `0x555555562c2d` and is now `0x555555562c33`. The instruction is 6 bytes long (`8b 05 89 f4 17 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e20bc` (`Down`): `00 00 a0 c1`. The lowest byte stands first. Reading does not change them. As a number that is `0xc1a00000`.

#### Step 7 of 447, line 121: `mov [Eye_Tilt], eax`

*the eye looks down*

```text
(gdb) x/i $rip
=> 0x555555562c33 <main+34>:    mov    DWORD PTR [rip+0x33a6eb],eax        # 0x55555589d324
(gdb) x/4xb 0x55555589d324
0x55555589d324:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc1a00000         3248488448             r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c39     <main.main_Next>    gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d324
0x55555589d324:    0x00    0x00    0xa0    0xc1
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d324`. It copies 4 bytes from `eax` into the memory at `[Eye_Tilt]`. The number is `0xc1a00000`. Before, the memory at `[Eye_Tilt]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562c33` and is now `0x555555562c39`. The instruction is 6 bytes long (`89 05 eb a6 33 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d324` were `00 00 00 00` and are now `00 00 a0 c1`. The lowest byte stands first. As a number that is `0xc1a00000`.

#### Step 8 of 447, line 123: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c39 <main.main_Next>:    call   0x555555564ed5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c3e     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe640, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe640, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe640, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe640, 0x7ffff4dbe82f}, v16_int8 = {0x40, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe640, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe640, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe640, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe640}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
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
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc1a00000` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x2`. `rdx` was `0x71c18690` and is now `0x0`. `rsi` was `0xbeeb8da01859f727` and is now `0x1`. `rdi` was `0x3c` and is now `0x7fffebd4d3ac`. `r8` was `0x910a2dedab16071a` and is now `0x1`. `r9` was `0x94d049bb133111eb` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe5e0`. `r11` was `0x206` and is now `0x1`. `rip` was `0x555555562c39` and is now `0x555555562c3e`. The instruction is 5 bytes long (`e8 97 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 447, line 124: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c3e <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c40     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c3e` and is now `0x555555562c40`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 447, line 125: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Next+7>:    je     0x555555562cb8 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c42     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c42`. The instruction is 2 bytes long (`74 76`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 447, line 126: `movss xmm0, [Step]`

*load the time of the picture*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Next+9>:    movss  xmm0,DWORD PTR [rip+0x32d3ee]        # 0x555555890038
(gdb) x/4xb 0x555555890038
0x555555890038:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c4a     <main.main_Next+17>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555890038
0x555555890038:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c888889, 0x0, 0x0, 0x0}, v2_double = {0x3c888889, 0x0}, v16_int8 = {0x89, 0x88, 0x88, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c888889, 0x0, 0x0, 0x0}, v2_int64 = {0x3c888889, 0x0}, uint128 = 0x3c888889}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555890038`. It copies one float, 4 bytes, from the memory at `[Step]` into `xmm0`. The number is 0.01666667. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c42` and is now `0x555555562c4a`. The instruction is 8 bytes long (`f3 0f 10 05 ee d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555890038`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 12 of 447, line 127: `mulss xmm0, [Turn_Speed]`

*degrees in this time*

```text
(gdb) x/i $rip
=> 0x555555562c4a <main.main_Next+17>:    mulss  xmm0,DWORD PTR [rip+0x17f45e]        # 0x5555556e20b0
(gdb) x/4xb 0x5555556e20b0
0x5555556e20b0:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c52     <main.main_Next+25>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e20b0
0x5555556e20b0:    0x00    0x00    0xf0    0x41
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e20b0`. That is the place that we call `Turn_Speed`. It calculates with the lowest float of each register: 0.01666667 × 30 = 0.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c4a` and is now `0x555555562c52`. The instruction is 8 bytes long (`f3 0f 59 05 5e f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e20b0` (`Turn_Speed`): `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 13 of 447, line 128: `addss xmm0, [Eye_Angle]`

*add the old angle*

```text
(gdb) x/i $rip
=> 0x555555562c52 <main.main_Next+25>:    addss  xmm0,DWORD PTR [rip+0x33a6c6]        # 0x55555589d320
(gdb) x/4xb 0x55555589d320
0x55555589d320:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c5a     <main.main_Next+33>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d320
0x55555589d320:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d320`. It calculates with the lowest float of each register: 0.5 + 0 = 0.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c52` and is now `0x555555562c5a`. The instruction is 8 bytes long (`f3 0f 58 05 c6 a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d320`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 14 of 447, line 129: `movss [Eye_Angle], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x555555562c5a <main.main_Next+33>:    movss  DWORD PTR [rip+0x33a6be],xmm0        # 0x55555589d320
(gdb) x/4xb 0x55555589d320
0x55555589d320:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c62     <main.main_Next+41>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d320
0x55555589d320:    0x00    0x00    0x00    0x3f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d320`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye_Angle]`. The number is 0.5.
- **Registers:**  `rip` was `0x555555562c5a` and is now `0x555555562c62`. The instruction is 8 bytes long (`f3 0f 11 05 be a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d320` were `00 00 00 00` and are now `00 00 00 3f`. The lowest byte stands first. As a float that is 0.5.

#### Step 15 of 447, line 130: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x555555562c62 <main.main_Next+41>:    call   0x555555562e10 <Cosine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c67     <main.main_Next+46>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfdb9, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfdb9, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7ffdb9, 0x0, 0x0, 0x0}, v2_double = {0x3f7ffdb9, 0x0}, v16_int8 = {0xb9, 0xfd, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xfdb9, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7ffdb9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7ffdb9, 0x0}, uint128 = 0x3f7ffdb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe123, 0x3f23, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe123, 0x3f23, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f23e123, 0x0, 0x0, 0x0}, v2_double = {0x3f23e123, 0x0}, v16_int8 = {0x23, 0xe1, 0x23, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe123, 0x3f23, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f23e123, 0x0, 0x0, 0x0}, v2_int64 = {0x3f23e123, 0x0}, uint128 = 0x3f23e123}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x29f8, 0x401c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x29f8, 0x401c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x401c29f8, 0x0, 0x0, 0x0}, v2_double = {0x401c29f8, 0x0}, v16_int8 = {0xf8, 0x29, 0x1c, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x29f8, 0x401c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x401c29f8, 0x0, 0x0, 0x0}, v2_int64 = {0x401c29f8, 0x0}, uint128 = 0x401c29f8}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.9999653. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c62` and is now `0x555555562c67`. The instruction is 5 bytes long (`e8 a9 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 447, line 131: `mulss xmm0, [Away]`

*so far from the middle*

```text
(gdb) x/i $rip
=> 0x555555562c67 <main.main_Next+46>:    mulss  xmm0,DWORD PTR [rip+0x17f445]        # 0x5555556e20b4
(gdb) x/4xb 0x5555556e20b4
0x5555556e20b4:    0x00    0x00    0x5c    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c6f     <main.main_Next+54>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e20b4
0x5555556e20b4:    0x00    0x00    0x5c    0xc3
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_double = {0xc35bfe0b, 0x0}, v16_int8 = {0xb, 0xfe, 0x5b, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_int64 = {0xc35bfe0b, 0x0}, uint128 = 0xc35bfe0b}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e20b4`. That is the place that we call `Away`. It calculates with the lowest float of each register: 0.9999653 × -220 = -219.9924. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c67` and is now `0x555555562c6f`. The instruction is 8 bytes long (`f3 0f 59 05 45 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e20b4` (`Away`): `00 00 5c c3`. The lowest byte stands first. Reading does not change them. As a float that is -220.

#### Step 17 of 447, line 132: `movss [Eye], xmm0`

*X of the eye*

```text
(gdb) x/i $rip
=> 0x555555562c6f <main.main_Next+54>:    movss  DWORD PTR [rip+0x33a69d],xmm0        # 0x55555589d314
(gdb) x/4xb 0x55555589d314
0x55555589d314:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c77     <main.main_Next+62>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d314
0x55555589d314:    0x0b    0xfe    0x5b    0xc3
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_double = {0xc35bfe0b, 0x0}, v16_int8 = {0xb, 0xfe, 0x5b, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_int64 = {0xc35bfe0b, 0x0}, uint128 = 0xc35bfe0b}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d314`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye]`. The number is -219.9924.
- **Registers:**  `rip` was `0x555555562c6f` and is now `0x555555562c77`. The instruction is 8 bytes long (`f3 0f 11 05 9d a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d314` were `00 00 00 00` and are now `0b fe 5b c3`. The lowest byte stands first. As a float that is -219.9924.

#### Step 18 of 447, line 133: `movss xmm0, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562c77 <main.main_Next+62>:    movss  xmm0,DWORD PTR [rip+0x33a6a1]        # 0x55555589d320
(gdb) x/4xb 0x55555589d320
0x55555589d320:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c7f     <main.main_Next+70>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d320
0x55555589d320:    0x00    0x00    0x00    0x3f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d320`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm0`. The number is 0.5. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c77` and is now `0x555555562c7f`. The instruction is 8 bytes long (`f3 0f 10 05 a1 a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d320`: `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 19 of 447, line 134: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x555555562c7f <main.main_Next+70>:    call   0x555555562e1a <Sine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c84     <main.main_Next+75>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf9be, 0x3c0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9be, 0x3c0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c0ef9be, 0x0, 0x0, 0x0}, v2_double = {0x3c0ef9be, 0x0}, v16_int8 = {0xbe, 0xf9, 0xe, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0xf9be, 0x3c0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c0ef9be, 0x0, 0x0, 0x0}, v2_int64 = {0x3c0ef9be, 0x0}, uint128 = 0x3c0ef9be}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xff2b, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xff2b, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7fff2b, 0x0, 0x0, 0x0}, v2_double = {0x3f7fff2b, 0x0}, v16_int8 = {0x2b, 0xff, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xff2b, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7fff2b, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7fff2b, 0x0}, uint128 = 0x3f7fff2b}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xb50f, 0x389f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb50f, 0x389f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x389fb50f, 0x0, 0x0, 0x0}, v2_double = {0x389fb50f, 0x0}, v16_int8 = {0xf, 0xb5, 0x9f, 0x38, 0x0 <repeats 12 times>}, v8_int16 = {0xb50f, 0x389f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x389fb50f, 0x0, 0x0, 0x0}, v2_int64 = {0x389fb50f, 0x0}, uint128 = 0x389fb50f}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.008726535. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c7f` and is now `0x555555562c84`. The instruction is 5 bytes long (`e8 96 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 447, line 135: `mulss xmm0, [Away]`

*so far from the middle*

```text
(gdb) x/i $rip
=> 0x555555562c84 <main.main_Next+75>:    mulss  xmm0,DWORD PTR [rip+0x17f428]        # 0x5555556e20b4
(gdb) x/4xb 0x5555556e20b4
0x5555556e20b4:    0x00    0x00    0x5c    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c8c     <main.main_Next+83>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e20b4
0x5555556e20b4:    0x00    0x00    0x5c    0xc3
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_double = {0xbff5bd3f, 0x0}, v16_int8 = {0x3f, 0xbd, 0xf5, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_int64 = {0xbff5bd3f, 0x0}, uint128 = 0xbff5bd3f}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e20b4`. That is the place that we call `Away`. It calculates with the lowest float of each register: 0.008726535 × -220 = -1.919838. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c84` and is now `0x555555562c8c`. The instruction is 8 bytes long (`f3 0f 59 05 28 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e20b4` (`Away`): `00 00 5c c3`. The lowest byte stands first. Reading does not change them. As a float that is -220.

#### Step 21 of 447, line 136: `movss [Eye+4], xmm0`

*Y of the eye*

```text
(gdb) x/i $rip
=> 0x555555562c8c <main.main_Next+83>:    movss  DWORD PTR [rip+0x33a684],xmm0        # 0x55555589d318
(gdb) x/4xb 0x55555589d318
0x55555589d318:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c94     <main.main_Next+91>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d318
0x55555589d318:    0x3f    0xbd    0xf5    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_double = {0xbff5bd3f, 0x0}, v16_int8 = {0x3f, 0xbd, 0xf5, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_int64 = {0xbff5bd3f, 0x0}, uint128 = 0xbff5bd3f}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d318`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye+4]`. The number is -1.919838.
- **Registers:**  `rip` was `0x555555562c8c` and is now `0x555555562c94`. The instruction is 8 bytes long (`f3 0f 11 05 84 a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d318` were `00 00 00 00` and are now `3f bd f5 bf`. The lowest byte stands first. As a float that is -1.919838.

#### Step 22 of 447, line 137: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x555555562c94 <main.main_Next+91>:    call   0x555555565c00 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c99     <main.main_Next+96>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8fb6, 0x3f70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8fb6, 0x3f70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f708fb6, 0x0, 0x0, 0x0}, v2_double = {0x3f708fb6, 0x0}, v16_int8 = {0xb6, 0x8f, 0x70, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x8fb6, 0x3f70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f708fb6, 0x0, 0x0, 0x0}, v2_int64 = {0x3f708fb6, 0x0}, uint128 = 0x3f708fb6}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe6f4, 0x3f44, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe6f4, 0x3f44, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f44e6f4, 0x0, 0x0, 0x0}, v2_double = {0x3f44e6f4, 0x0}, v16_int8 = {0xf4, 0xe6, 0x44, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe6f4, 0x3f44, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f44e6f4, 0x0, 0x0, 0x0}, v2_int64 = {0x3f44e6f4, 0x0}, uint128 = 0x3f44e6f4}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x9a21, 0x3b43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9a21, 0x3b43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3b439a21, 0x0, 0x0, 0x0}, v2_double = {0x3b439a21, 0x0}, v16_int8 = {0x21, 0x9a, 0x43, 0x3b, 0x0 <repeats 12 times>}, v8_int16 = {0x9a21, 0x3b43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3b439a21, 0x0, 0x0, 0x0}, v2_int64 = {0x3b439a21, 0x0}, uint128 = 0x3b439a21}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x1bb4, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1bb4, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eaf1bb4, 0x0, 0x0, 0x0}, v2_double = {0x3eaf1bb4, 0x0}, v16_int8 = {0xb4, 0x1b, 0xaf, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x1bb4, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eaf1bb4, 0x0, 0x0, 0x0}, v2_int64 = {0x3eaf1bb4, 0x0}, uint128 = 0x3eaf1bb4}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1d43, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1d43, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eaf1d43, 0x0, 0x0, 0x0}, v2_double = {0x3eaf1d43, 0x0}, v16_int8 = {0x43, 0x1d, 0xaf, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x1d43, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eaf1d43, 0x0, 0x0, 0x0}, v2_int64 = {0x3eaf1d43, 0x0}, uint128 = 0x3eaf1d43}
```

- **What:** It calls a function that we did not write: `Set_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c94` and is now `0x555555562c99`. The instruction is 5 bytes long (`e8 67 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 447, line 138: `lea rdi, [House_Corners]`

*load the corners*

```text
(gdb) x/i $rip
=> 0x555555562c99 <main.main_Next+96>:    lea    rdi,[rip+0x17f376]        # 0x5555556e2016
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562ca0     <main.main_Next+103>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2016` goes into `rdi`. This is the address of `House_Corners`.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x5555556e2016`. `rip` was `0x555555562c99` and is now `0x555555562ca0`. The instruction is 7 bytes long (`48 8d 3d 76 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 447, line 139: `lea rsi, [House_Edges]`

*load the edges*

```text
(gdb) x/i $rip
=> 0x555555562ca0 <main.main_Next+103>:    lea    rsi,[rip+0x17f3e7]        # 0x5555556e208e
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
* rsi 0x5555556e208e     93824993861774         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562ca7     <main.main_Next+110>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e208e` goes into `rsi`. This is the address of `House_Edges`.
- **Registers:**  `rsi` was `0x1` and is now `0x5555556e208e`. `rip` was `0x555555562ca0` and is now `0x555555562ca7`. The instruction is 7 bytes long (`48 8d 35 e7 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 447, line 140: `mov edx, 17`

*load the number of edges*

```text
(gdb) x/i $rip
=> 0x555555562ca7 <main.main_Next+110>:    mov    edx,0x11
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x11               17                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556e208e     93824993861774         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562cac     <main.main_Next+115>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** It puts the number 17 (in hex `0x11`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x11`. `rip` was `0x555555562ca7` and is now `0x555555562cac`. The instruction is 5 bytes long (`ba 11 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 447, line 141: `call Draw_Edges`

*draw them*

```text
(gdb) x/i $rip
=> 0x555555562cac <main.main_Next+115>:    call   0x555555562bd0 <Draw_Edges.Draw_Edges_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x11               17                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556e208e     93824993861774         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7b8     0x7fffffffe7b8       * rip    0x555555562bd0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b8:    0x0000555555562cb1    0x0000000000000000
0x7fffffffe7c8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7d8:    0x00007fffffffe8f8    0x00000001ffffe908
0x7fffffffe7e8:    0x0000555555562c11    0x00007fffffffe820
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562cb1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Edges`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe7c0` and is now `0x7fffffffe7b8`. `rip` was `0x555555562cac` and is now `0x555555562bd0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7b8`, holds `b1 2c 56 55 55 55 00 00`. As a number that is `0x555555562cb1`.

#### Step 27 of 447, line 81: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <Draw_Edges.Draw_Edges_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x11               17                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556e208e     93824993861774         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562bd1     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7b8` becomes `0x7fffffffe7b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7b8` and is now `0x7fffffffe7b0`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 28 of 447, line 82: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <Draw_Edges.Draw_Edges_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x11               17                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556e208e     93824993861774         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7a8     0x7fffffffe7a8       * rip    0x555555562bd3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
0x7fffffffe7b8:    0x0000555555562cb1    0x0000000000000000
0x7fffffffe7c8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7d8:    0x00007fffffffe8f8    0x00000001ffffe908
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7b0` becomes `0x7fffffffe7a8`. Then the number `0x7fffffffe8f8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7b0` and is now `0x7fffffffe7a8`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7a8`, holds `f8 e8 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe8f8`.

#### Step 29 of 447, line 83: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <Draw_Edges.Draw_Edges_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x11               17                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556e208e     93824993861774         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bd5     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7a8` becomes `0x7fffffffe7a0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7a8` and is now `0x7fffffffe7a0`. `rip` was `0x555555562bd3` and is now `0x555555562bd5`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7a0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 30 of 447, line 84: `mov rbx, rdi`

*keep the corners*

```text
(gdb) x/i $rip
=> 0x555555562bd5 <Draw_Edges.Draw_Edges_Push_Registers+5>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
* rbx 0x5555556e2016     93824993861654         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x11               17                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556e208e     93824993861774         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bd8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x5555556e2016`. Before, `rbx` held `0`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x5555556e2016`. `rip` was `0x555555562bd5` and is now `0x555555562bd8`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 447, line 85: `mov r12, rsi`

*keep the edges*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <Draw_Edges.Draw_Edges_Push_Registers+8>:    mov    r12,rsi
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x11               17                   * r12 0x5555556e208e     93824993861774         es     0x0                0
  rsi 0x5555556e208e     93824993861774         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bdb     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It copies 8 bytes from `rsi` into `r12`. The number is `0x5555556e208e`. Before, `r12` held `0x7fffffffe8f8`. That old number is gone now. `rsi` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7fffffffe8f8` and is now `0x5555556e208e`. `rip` was `0x555555562bd8` and is now `0x555555562bdb`. The instruction is 3 bytes long (`49 89 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 447, line 86: `mov r13d, edx`

*keep their number*

```text
(gdb) x/i $rip
=> 0x555555562bdb <Draw_Edges.Draw_Edges_Push_Registers+11>:    mov    r13d,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x11               17                     r12 0x5555556e208e     93824993861774         es     0x0                0
  rsi 0x5555556e208e     93824993861774       * r13 0x11               17                     fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bde     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It copies 4 bytes from `edx` into `r13d`. The number is 17 (in hex `0x11`). Before, `r13d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x11`. `rip` was `0x555555562bdb` and is now `0x555555562bde`. The instruction is 3 bytes long (`41 89 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 447, line 88: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bde <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x5555556e208e
0x5555556e208e:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x11               17                     r12 0x5555556e208e     93824993861774         es     0x0                0
  rsi 0x5555556e208e     93824993861774         r13 0x11               17                     fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e208e
0x5555556e208e:    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e208e`. That is the address: `0x5555556e208e`. That is the place that we call `House_Edges`. It takes the small number `0` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e208e` (`House_Edges`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 34 of 447, line 89: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562be3 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x11               17                     r12 0x5555556e208e     93824993861774         es     0x0                0
  rsi 0x5555556e208e     93824993861774         r13 0x11               17                     fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be6     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 0 × 12 = 0. The result goes into `eax`.
- **Registers:**  `rip` was `0x555555562be3` and is now `0x555555562be6`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 447, line 90: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x555555562be6 <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x5555556e208f
0x5555556e208f:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654       * r10 0x1                1                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x11               17                     r12 0x5555556e208e     93824993861774         es     0x0                0
  rsi 0x5555556e208e     93824993861774         r13 0x11               17                     fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e208f
0x5555556e208f:    0x01
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e208e`. It calculates `r12+0x1` and gets `0x5555556e208f`. That is the place that we call `House_Edges+1`. It takes the small number `1` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `r10` was `0x7fffffffe5e0` and is now `0x1`. `rip` was `0x555555562be6` and is now `0x555555562bec`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e208f` (`House_Edges+1`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 36 of 447, line 91: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562bec <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654       * r10 0xc                12                     ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x11               17                     r12 0x5555556e208e     93824993861774         es     0x0                0
  rsi 0x5555556e208e     93824993861774         r13 0x11               17                     fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 1 × 12 = 12. The result goes into `r10d`.
- **Registers:**  `r10` was `0x1` and is now `0xc`. `rip` was `0x555555562bec` and is now `0x555555562bf0`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 447, line 92: `lea rdi, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <Draw_Edges.Draw_Edges_Next+18>:    lea    rdi,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0xc                12                     ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x11               17                     r12 0x5555556e208e     93824993861774         es     0x0                0
  rsi 0x5555556e208e     93824993861774         r13 0x11               17                     fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf4     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2016` and `rax` holds `0`. The result `0x5555556e2016` goes into `rdi`. This is the address of `House_Corners`.
- **Registers:**  `rip` was `0x555555562bf0` and is now `0x555555562bf4`. The instruction is 4 bytes long (`48 8d 3c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 447, line 93: `lea rsi, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Draw_Edges.Draw_Edges_Next+22>:    lea    rsi,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0xc                12                     ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x11               17                     r12 0x5555556e208e     93824993861774         es     0x0                0
* rsi 0x5555556e2022     93824993861666         r13 0x11               17                     fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2016` and `r10` holds 12 (in hex `0xc`). The result `0x5555556e2022` goes into `rsi`. This is the address of `House_Corners+12`.
- **Registers:**  `rsi` was `0x5555556e208e` and is now `0x5555556e2022`. `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`4a 8d 34 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 447, line 94: `mov edx, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Draw_Edges.Draw_Edges_Next+26>:    mov    edx,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0xc                12                     ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0xff88ff39         4287168313             r12 0x5555556e208e     93824993861774         es     0x0                0
  rsi 0x5555556e2022     93824993861666         r13 0x11               17                     fs     0x0                0
  rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bfd     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It puts the number `0xff88ff39` into `edx`. That fills 4 bytes. Before, `edx` held 17 (in hex `0x11`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x11` and is now `0xff88ff39`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`ba 39 ff 88 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 447, line 95: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Draw_Edges.Draw_Edges_Next+31>:    call   0x555555565daf <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x555555905f08     93824996105992         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0xc                12                     ss     0x2b               43
* rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0x555555905f08     93824996105992         r12 0x5555556e208e     93824993861774         es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x11               17                     fs     0x0                0
* rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c02     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4372, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4372, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43720000, 0x0, 0x0, 0x0}, v2_double = {0x43720000, 0x0}, v16_int8 = {0x0, 0x0, 0x72, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4372, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43720000, 0x0, 0x0, 0x0}, v2_int64 = {0x43720000, 0x0}, uint128 = 0x43720000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc5a931, 0x0, 0x0, 0x0}, v2_double = {0x3fc5a931, 0x0}, v16_int8 = {0x31, 0xa9, 0xc5, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc5a931, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc5a931, 0x0}, uint128 = 0x3fc5a931}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x439ccc47, 0x0, 0x0, 0x0}, v2_double = {0x439ccc47, 0x0}, v16_int8 = {0x47, 0xcc, 0x9c, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x439ccc47, 0x0, 0x0, 0x0}, v2_int64 = {0x439ccc47, 0x0}, uint128 = 0x439ccc47}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x718e, 0xc21d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x718e, 0xc21d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc21d718e, 0x0, 0x0, 0x0}, v2_double = {0xc21d718e, 0x0}, v16_int8 = {0x8e, 0x71, 0x1d, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x718e, 0xc21d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc21d718e, 0x0, 0x0, 0x0}, v2_int64 = {0xc21d718e, 0x0}, uint128 = 0xc21d718e}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905f08`. `rcx` was `0x2` and is now `0xff`. `rdx` was `0xff88ff39` and is now `0x555555905f08`. `rsi` was `0x5555556e2022` and is now `0x555558043450`. `rdi` was `0x5555556e2016` and is now `0x555558043450`. `r8` was `0x1` and is now `0x5555580a4d10`. `rip` was `0x555555562bfd` and is now `0x555555562c02`. The instruction is 5 bytes long (`e8 ad 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 447, line 96: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x555555562c02 <Draw_Edges.Draw_Edges_Next+36>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0xc                12                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992       * r12 0x5555556e2090     93824993861776         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x11               17                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c06     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r12` held `0x5555556e208e`. The processor calculates 0x5555556e208e + 2 = 0x5555556e2090 and puts the result into `r12`.
- **Registers:**  `r12` was `0x5555556e208e` and is now `0x5555556e2090`. `rip` was `0x555555562c02` and is now `0x555555562c06`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 447, line 97: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Edges.Draw_Edges_Next+40>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0xc                12                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2090     93824993861776         es     0x0                0
  rsi 0x555558043450     93825037251664       * r13 0x10               16                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r13d` held 17 (in hex `0x11`). `dec` subtracts 1, and now it holds 16 (in hex `0x10`).
- **Registers:**  `r13` was `0x11` and is now `0x10`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 447, line 98: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c09 <Draw_Edges.Draw_Edges_Next+43>:    jne    0x555555562bde <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0xc                12                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2090     93824993861776         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x10               16                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bde     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562bde`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 447, line 88: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bde <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x5555556e2090
0x5555556e2090:    0x01
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0xc                12                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2090     93824993861776         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x10               16                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2090
0x5555556e2090:    0x01
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2090`. That is the address: `0x5555556e2090`. That is the place that we call `House_Edges+2`. It takes the small number `1` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rax` was `0x555555905f08` and is now `0x1`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2090` (`House_Edges+2`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 45 of 447, line 89: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562be3 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0xc                12                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2090     93824993861776         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x10               16                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be6     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 1 × 12 = 12. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rip` was `0x555555562be3` and is now `0x555555562be6`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 447, line 90: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x555555562be6 <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x5555556e2091
0x5555556e2091:    0x02
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654       * r10 0x2                2                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2090     93824993861776         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x10               16                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2091
0x5555556e2091:    0x02
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2090`. It calculates `r12+0x1` and gets `0x5555556e2091`. That is the place that we call `House_Edges+3`. It takes the small number `2` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `r10` was `0xc` and is now `0x2`. `rip` was `0x555555562be6` and is now `0x555555562bec`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2091` (`House_Edges+3`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 47 of 447, line 91: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562bec <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654       * r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2090     93824993861776         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x10               16                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 2 × 12 = 24. The result goes into `r10d`.
- **Registers:**  `r10` was `0x2` and is now `0x18`. `rip` was `0x555555562bec` and is now `0x555555562bf0`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 447, line 92: `lea rdi, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <Draw_Edges.Draw_Edges_Next+18>:    lea    rdi,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2090     93824993861776         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x10               16                     fs     0x0                0
* rdi 0x5555556e2022     93824993861666         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf4     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2016` and `rax` holds 12 (in hex `0xc`). The result `0x5555556e2022` goes into `rdi`. This is the address of `House_Corners+12`.
- **Registers:**  `rdi` was `0x555558043450` and is now `0x5555556e2022`. `rip` was `0x555555562bf0` and is now `0x555555562bf4`. The instruction is 4 bytes long (`48 8d 3c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 447, line 93: `lea rsi, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Draw_Edges.Draw_Edges_Next+22>:    lea    rsi,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2090     93824993861776         es     0x0                0
* rsi 0x5555556e202e     93824993861678         r13 0x10               16                     fs     0x0                0
  rdi 0x5555556e2022     93824993861666         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2016` and `r10` holds 24 (in hex `0x18`). The result `0x5555556e202e` goes into `rsi`. This is the address of `House_Corners+24`.
- **Registers:**  `rsi` was `0x555558043450` and is now `0x5555556e202e`. `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`4a 8d 34 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 447, line 94: `mov edx, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Draw_Edges.Draw_Edges_Next+26>:    mov    edx,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0xff88ff39         4287168313             r12 0x5555556e2090     93824993861776         es     0x0                0
  rsi 0x5555556e202e     93824993861678         r13 0x10               16                     fs     0x0                0
  rdi 0x5555556e2022     93824993861666         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bfd     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It puts the number `0xff88ff39` into `edx`. That fills 4 bytes. Before, `edx` held `0x55905f08`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905f08` and is now `0xff88ff39`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`ba 39 ff 88 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 447, line 95: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Draw_Edges.Draw_Edges_Next+31>:    call   0x555555565daf <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x555555905f08     93824996105992         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0x555555905f08     93824996105992         r12 0x5555556e2090     93824993861776         es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x10               16                     fs     0x0                0
* rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c02     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43710000, 0x0, 0x0, 0x0}, v2_double = {0x43710000, 0x0}, v16_int8 = {0x0, 0x0, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43710000, 0x0, 0x0, 0x0}, v2_int64 = {0x43710000, 0x0}, uint128 = 0x43710000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f87fe7a, 0x0, 0x0, 0x0}, v2_double = {0x3f87fe7a, 0x0}, v16_int8 = {0x7a, 0xfe, 0x87, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f87fe7a, 0x0, 0x0, 0x0}, v2_int64 = {0x3f87fe7a, 0x0}, uint128 = 0x3f87fe7a}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4371d1b2, 0x0, 0x0, 0x0}, v2_double = {0x4371d1b2, 0x0}, v16_int8 = {0xb2, 0xd1, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4371d1b2, 0x0, 0x0, 0x0}, v2_int64 = {0x4371d1b2, 0x0}, uint128 = 0x4371d1b2}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3fee, 0xc21c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3fee, 0xc21c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc21c3fee, 0x0, 0x0, 0x0}, v2_double = {0xc21c3fee, 0x0}, v16_int8 = {0xee, 0x3f, 0x1c, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x3fee, 0xc21c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc21c3fee, 0x0, 0x0, 0x0}, v2_int64 = {0xc21c3fee, 0x0}, uint128 = 0xc21c3fee}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc` and is now `0x555555905f08`. `rdx` was `0xff88ff39` and is now `0x555555905f08`. `rsi` was `0x5555556e202e` and is now `0x555558043450`. `rdi` was `0x5555556e2022` and is now `0x555558043450`. `rip` was `0x555555562bfd` and is now `0x555555562c02`. The instruction is 5 bytes long (`e8 ad 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 447, line 96: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x555555562c02 <Draw_Edges.Draw_Edges_Next+36>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992       * r12 0x5555556e2092     93824993861778         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x10               16                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c06     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r12` held `0x5555556e2090`. The processor calculates 0x5555556e2090 + 2 = 0x5555556e2092 and puts the result into `r12`.
- **Registers:**  `r12` was `0x5555556e2090` and is now `0x5555556e2092`. `rip` was `0x555555562c02` and is now `0x555555562c06`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 447, line 97: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Edges.Draw_Edges_Next+40>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2092     93824993861778         es     0x0                0
  rsi 0x555558043450     93825037251664       * r13 0xf                15                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r13d` held 16 (in hex `0x10`). `dec` subtracts 1, and now it holds 15 (in hex `0xf`).
- **Registers:**  `r13` was `0x10` and is now `0xf`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 447, line 98: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c09 <Draw_Edges.Draw_Edges_Next+43>:    jne    0x555555562bde <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2092     93824993861778         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0xf                15                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bde     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562bde`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 447, line 88: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bde <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x5555556e2092
0x5555556e2092:    0x02
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2092     93824993861778         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0xf                15                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2092
0x5555556e2092:    0x02
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2092`. That is the address: `0x5555556e2092`. That is the place that we call `House_Edges+4`. It takes the small number `2` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `rax` was `0x555555905f08` and is now `0x2`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2092` (`House_Edges+4`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 56 of 447, line 89: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562be3 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2092     93824993861778         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0xf                15                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be6     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 2 × 12 = 24. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0x18`. `rip` was `0x555555562be3` and is now `0x555555562be6`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 447, line 90: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x555555562be6 <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x5555556e2093
0x5555556e2093:    0x03
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654       * r10 0x3                3                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2092     93824993861778         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0xf                15                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2093
0x5555556e2093:    0x03
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2092`. It calculates `r12+0x1` and gets `0x5555556e2093`. That is the place that we call `House_Edges+5`. It takes the small number `3` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `3`.
- **Registers:**  `r10` was `0x18` and is now `0x3`. `rip` was `0x555555562be6` and is now `0x555555562bec`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2093` (`House_Edges+5`): `03`. The lowest byte stands first. Reading does not change them.

#### Step 58 of 447, line 91: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562bec <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654       * r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2092     93824993861778         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0xf                15                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 3 × 12 = 36. The result goes into `r10d`.
- **Registers:**  `r10` was `0x3` and is now `0x24`. `rip` was `0x555555562bec` and is now `0x555555562bf0`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 447, line 92: `lea rdi, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <Draw_Edges.Draw_Edges_Next+18>:    lea    rdi,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2092     93824993861778         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0xf                15                     fs     0x0                0
* rdi 0x5555556e202e     93824993861678         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf4     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2016` and `rax` holds 24 (in hex `0x18`). The result `0x5555556e202e` goes into `rdi`. This is the address of `House_Corners+24`.
- **Registers:**  `rdi` was `0x555558043450` and is now `0x5555556e202e`. `rip` was `0x555555562bf0` and is now `0x555555562bf4`. The instruction is 4 bytes long (`48 8d 3c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 447, line 93: `lea rsi, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Draw_Edges.Draw_Edges_Next+22>:    lea    rsi,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2092     93824993861778         es     0x0                0
* rsi 0x5555556e203a     93824993861690         r13 0xf                15                     fs     0x0                0
  rdi 0x5555556e202e     93824993861678         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2016` and `r10` holds 36 (in hex `0x24`). The result `0x5555556e203a` goes into `rsi`. This is the address of `House_Corners+36`.
- **Registers:**  `rsi` was `0x555558043450` and is now `0x5555556e203a`. `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`4a 8d 34 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 447, line 94: `mov edx, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Draw_Edges.Draw_Edges_Next+26>:    mov    edx,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0xff88ff39         4287168313             r12 0x5555556e2092     93824993861778         es     0x0                0
  rsi 0x5555556e203a     93824993861690         r13 0xf                15                     fs     0x0                0
  rdi 0x5555556e202e     93824993861678         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bfd     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It puts the number `0xff88ff39` into `edx`. That fills 4 bytes. Before, `edx` held `0x55905f08`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905f08` and is now `0xff88ff39`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`ba 39 ff 88 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 447, line 95: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Draw_Edges.Draw_Edges_Next+31>:    call   0x555555565daf <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x555555905f08     93824996105992         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0x555555905f08     93824996105992         r12 0x5555556e2092     93824993861778         es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0xf                15                     fs     0x0                0
* rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c02     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff62b, 0x0}, v16_int8 = {0x2b, 0xf6, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff62b, 0x0}, uint128 = 0xbf7ff62b}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x8000, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8000, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x439c8000, 0x0, 0x0, 0x0}, v2_double = {0x439c8000, 0x0}, v16_int8 = {0x0, 0x80, 0x9c, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x8000, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x439c8000, 0x0, 0x0, 0x0}, v2_int64 = {0x439c8000, 0x0}, uint128 = 0x439c8000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f879ff3, 0x0, 0x0, 0x0}, v2_double = {0x3f879ff3, 0x0}, v16_int8 = {0xf3, 0x9f, 0x87, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f879ff3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f879ff3, 0x0}, uint128 = 0x3f879ff3}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x437163ab, 0x0, 0x0, 0x0}, v2_double = {0x437163ab, 0x0}, v16_int8 = {0xab, 0x63, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x437163ab, 0x0, 0x0, 0x0}, v2_int64 = {0x437163ab, 0x0}, uint128 = 0x437163ab}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x86ca, 0xc292, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x86ca, 0xc292, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc29286ca, 0x0, 0x0, 0x0}, v2_double = {0xc29286ca, 0x0}, v16_int8 = {0xca, 0x86, 0x92, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x86ca, 0xc292, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc29286ca, 0x0, 0x0, 0x0}, v2_int64 = {0xc29286ca, 0x0}, uint128 = 0xc29286ca}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x18` and is now `0x555555905f08`. `rdx` was `0xff88ff39` and is now `0x555555905f08`. `rsi` was `0x5555556e203a` and is now `0x555558043450`. `rdi` was `0x5555556e202e` and is now `0x555558043450`. `rip` was `0x555555562bfd` and is now `0x555555562c02`. The instruction is 5 bytes long (`e8 ad 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 447, line 96: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x555555562c02 <Draw_Edges.Draw_Edges_Next+36>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992       * r12 0x5555556e2094     93824993861780         es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0xf                15                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c06     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r12` held `0x5555556e2092`. The processor calculates 0x5555556e2092 + 2 = 0x5555556e2094 and puts the result into `r12`.
- **Registers:**  `r12` was `0x5555556e2092` and is now `0x5555556e2094`. `rip` was `0x555555562c02` and is now `0x555555562c06`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 447, line 97: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Edges.Draw_Edges_Next+40>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x24               36                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x5555556e2094     93824993861780         es     0x0                0
  rsi 0x555558043450     93825037251664       * r13 0xe                14                     fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r13d` held 15 (in hex `0xf`). `dec` subtracts 1, and now it holds 14 (in hex `0xe`).
- **Registers:**  `r13` was `0xf` and is now `0xe`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 48 to 150 of the 337 steps of `cube`.** You find all of them in the extra book [53-projection.pdf](../textbook/steps/53-projection.pdf).

**This page shows the steps 1 to 64 of the 447 steps of `house`.** You find all of them in the extra book [53-projection.pdf](../textbook/steps/53-projection.pdf).

---

## More Programs

The extra book [53-projection.pdf](../textbook/steps/53-projection.pdf) shows the steps of the other programs of this chapter, too: `broken` (347), `fixed` (337), `floor` (758), `fly` (967).

[Back to Week 76](WEEK076.md)
