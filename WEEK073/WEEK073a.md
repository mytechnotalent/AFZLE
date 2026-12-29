# Week 73a: Every Line and Every Step in GDB

This is the second notebook of [Week 73](WEEK073.md), *Angles, Sine and Cosine: Calculating Them Yourself and Going Back*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 72a](../WEEK072/WEEK072a.md) has stopped. There you also find the source code of `table`, and the way into `gdb`.

#### Step 10 of 167, line 72: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bfa <main.main_Next+34>:    movss  DWORD PTR [rip+0x1843da],xmm0        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2023     93824993861667         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c02     <main.main_Next+42>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x1e    0x00    0x80    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is 1.000004.
- **Registers:**  `rip` was `0x555555562bfa` and is now `0x555555562c02`. The instruction is 8 bytes long (`f3 0f 11 05 da 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fdc` were `00 00 00 00` and are now `1e 00 80 3f`. The lowest byte stands first. As a float that is 1.000004.

#### Step 11 of 167, line 73: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c02 <main.main_Next+42>:    lea    rdi,[rip+0x17f407]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2023     93824993861667         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c09     <main.main_Next+49>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562c02` and is now `0x555555562c09`. The instruction is 7 bytes long (`48 8d 3d 07 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 167, line 74: `cvtss2sd xmm0, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Next+49>:    cvtss2sd xmm0,DWORD PTR [rip+0x1843c3]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2023     93824993861667         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c11     <main.main_Next+57>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562c11`. The instruction is 8 bytes long (`f3 0f 5a 05 c3 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 13 of 167, line 75: `cvtss2sd xmm1, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c11 <main.main_Next+57>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843bf]        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2023     93824993861667         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c19     <main.main_Next+65>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c11` and is now `0x555555562c19`. The instruction is 8 bytes long (`f3 0f 5a 0d bf 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 14 of 167, line 76: `cvtss2sd xmm2, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c19 <main.main_Next+65>:    cvtss2sd xmm2,DWORD PTR [rip+0x1843bb]        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x1e    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2023     93824993861667         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c21     <main.main_Next+73>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x1e    0x00    0x80    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0x3ff00003, 0x0, 0x0}, v2_double = {0x3ff00003c0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0x3, 0x0, 0xf0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0x3ff00003, 0x0, 0x0}, v2_int64 = {0x3ff00003c0000000, 0x0}, uint128 = 0x3ff00003c0000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It makes a double (8 bytes) from the float 1.000004. The result is 1.000003576. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c19` and is now `0x555555562c21`. The instruction is 8 bytes long (`f3 0f 5a 15 bb 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fdc`: `1e 00 80 3f`. The lowest byte stands first. Reading does not change them. As a float that is 1.000004.

#### Step 15 of 167, line 77: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Next+73>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2023     93824993861667         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c26     <main.main_Next+78>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rip` was `0x555555562c21` and is now `0x555555562c26`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 167, line 78: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+78>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2023     93824993861667       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2b     <main.main_Next+83>   gs_base 0x0                0
* r8  0x18               24                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2020, 0x2020, 0x2030, 0x2020, 0x2e30, 0x3030, 0x3030, 0x2020}, v8_half = {0x2020, 0x2020, 0x2030, 0x2020, 0x2e30, 0x3030, 0x3030, 0x2020}, v4_float = {0x20202020, 0x20202030, 0x30302e30, 0x20203030}, v2_double = {0x2020203020202020, 0x2020303030302e30}, v16_int8 = {0x20, 0x20, 0x20, 0x20, 0x30, 0x20, 0x20, 0x20, 0x30, 0x2e, 0x30, 0x30, 0x30, 0x30, 0x20, 0x20}, v8_int16 = {0x2020, 0x2020, 0x2030, 0x2020, 0x2e30, 0x3030, 0x3030, 0x2020}, v4_int32 = {0x20202020, 0x20202030, 0x30302e30, 0x20203030}, v2_int64 = {0x2020203020202020, 0x2020303030302e30}, uint128 = 0x2020303030302e302020203020202020}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2e30, 0x3030, 0x3030, 0x2020, 0x3120, 0x302e, 0x3030, 0xa30}, v8_half = {0x2e30, 0x3030, 0x3030, 0x2020, 0x3120, 0x302e, 0x3030, 0xa30}, v4_float = {0x30302e30, 0x20203030, 0x302e3120, 0xa303030}, v2_double = {0x2020303030302e30, 0xa303030302e3120}, v16_int8 = {0x30, 0x2e, 0x30, 0x30, 0x30, 0x30, 0x20, 0x20, 0x20, 0x31, 0x2e, 0x30, 0x30, 0x30, 0x30, 0xa}, v8_int16 = {0x2e30, 0x3030, 0x3030, 0x2020, 0x3120, 0x302e, 0x3030, 0xa30}, v4_int32 = {0x30302e30, 0x20203030, 0x302e3120, 0xa303030}, v2_int64 = {0x2020303030302e30, 0xa303030302e3120}, uint128 = 0xa303030302e31202020303030302e30}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x18`. `rcx` was `0x5555556e0d58` and is now `0x0`. `rdx` was `0x7fffffffe9d8` and is now `0x0`. `rsi` was `0x7fffffffe9c8` and is now `0x7fffffffe6e0`. `rdi` was `0x5555556e2010` and is now `0x7fffffffe6b0`. `r8` was `0x7ffff7c12680` and is now `0x18`. `r9` was `0x7ffff7c13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x7ffff7aa6ee0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562c26` and is now `0x555555562c2b`. The instruction is 5 bytes long (`e8 55 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 167, line 79: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Next+83>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2f     <main.main_Next+87>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x5555556e2023`. The processor calculates 0x5555556e2023 + 4 = 0x5555556e2027 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2023` and is now `0x5555556e2027`. `rip` was `0x555555562c2b` and is now `0x555555562c2f`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 167, line 80: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+87>:    lea    rax,[rip+0x17f411]        # 0x5555556e2047
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c36     <main.main_Next+94>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2047` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2047`. `rip` was `0x555555562c2f` and is now `0x555555562c36`. The instruction is 7 bytes long (`48 8d 05 11 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 167, line 81: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+94>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c39     <main.main_Next+97>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2027`, with `rax`, which holds `0x5555556e2047`. Secretly it subtracts: 0x5555556e2027 − 0x5555556e2047 = -32. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c36` and is now `0x555555562c39`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 167, line 82: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c39 <main.main_Next+97>:    jb     0x555555562bd8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd8     <main.main_Next>    gs_base 0x0                0
  r8  0x18               24                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c39` and is now `0x555555562bd8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 167, line 65: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2027
0x5555556e2027:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
* rax 0x41f00000         1106247680             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bda     <main.main_Next+2>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2027
0x5555556e2027:    0x00    0x00    0xf0    0x41
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2027`. That is the address: `0x5555556e2027`. That is the place that we call `Angles+4`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0x41f00000`. Before, `eax` held `0x556e2047`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e2047` and is now `0x41f00000`. `rip` was `0x555555562bd8` and is now `0x555555562bda`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2027` (`Angles+4`): `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a number that is `0x41f00000`.

#### Step 22 of 167, line 66: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bda <main.main_Next+2>:    mov    DWORD PTR [rip+0x1843f4],eax        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x41f00000         1106247680             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be0     <main.main_Next+8>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xf0    0x41
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0x41f00000`. Before, the memory at `[Now]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562bda` and is now `0x555555562be0`. The instruction is 6 bytes long (`89 05 f4 43 18 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 00 00` and are now `00 00 f0 41`. The lowest byte stands first. As a number that is `0x41f00000`.

#### Step 23 of 167, line 67: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2027
0x5555556e2027:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x41f00000         1106247680             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be4     <main.main_Next+12>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2027
0x5555556e2027:    0x00    0x00    0xf0    0x41
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41f00000, 0x0, 0x0, 0x0}, v2_double = {0x41f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41f00000, 0x0}, uint128 = 0x41f00000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2027`. That is the address: `0x5555556e2027`. That is the place that we call `Angles+4`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 30. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2027` (`Angles+4`): `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 24 of 167, line 68: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main.main_Next+12>:    call   0x555555562d8a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be9     <main.main_Next+17>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x7645, 0x3f74, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7645, 0x3f74, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f747645, 0x0, 0x0, 0x0}, v2_double = {0x3f747645, 0x0}, v16_int8 = {0x45, 0x76, 0x74, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x7645, 0x3f74, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f747645, 0x0, 0x0, 0x0}, v2_int64 = {0x3f747645, 0x0}, uint128 = 0x3f747645}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5e23, 0x3e8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5e23, 0x3e8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e8c5e23, 0x0, 0x0, 0x0}, v2_double = {0x3e8c5e23, 0x0}, v16_int8 = {0x23, 0x5e, 0x8c, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x5e23, 0x3e8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e8c5e23, 0x0, 0x0, 0x0}, v2_int64 = {0x3e8c5e23, 0x0}, uint128 = 0x3e8c5e23}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.5. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x41f00000` and is now `0x0`. `rip` was `0x555555562be4` and is now `0x555555562be9`. The instruction is 5 bytes long (`e8 a1 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 167, line 69: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562be9 <main.main_Next+17>:    movss  DWORD PTR [rip+0x1843e7],xmm0        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf1     <main.main_Next+25>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x00    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is 0.5.
- **Registers:**  `rip` was `0x555555562be9` and is now `0x555555562bf1`. The instruction is 8 bytes long (`f3 0f 11 05 e7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd8` were `00 00 00 00` and are now `00 00 00 3f`. The lowest byte stands first. As a float that is 0.5.

#### Step 26 of 167, line 70: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2027
0x5555556e2027:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf5     <main.main_Next+29>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2027
0x5555556e2027:    0x00    0x00    0xf0    0x41
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41f00000, 0x0, 0x0, 0x0}, v2_double = {0x41f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41f00000, 0x0}, uint128 = 0x41f00000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2027`. That is the address: `0x5555556e2027`. That is the place that we call `Angles+4`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 30. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf5`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2027` (`Angles+4`): `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 27 of 167, line 71: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x555555562bf5 <main.main_Next+29>:    call   0x555555562d80 <Cosine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bfa     <main.main_Next+34>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_double = {0x3f5db3d8, 0x0}, v16_int8 = {0xd8, 0xb3, 0x5d, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_int64 = {0x3f5db3d8, 0x0}, uint128 = 0x3f5db3d8}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xb5d6, 0x3f53, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb5d6, 0x3f53, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f53b5d6, 0x0, 0x0, 0x0}, v2_double = {0x3f53b5d6, 0x0}, v16_int8 = {0xd6, 0xb5, 0x53, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xb5d6, 0x3f53, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f53b5d6, 0x0, 0x0, 0x0}, v2_int64 = {0x3f53b5d6, 0x0}, uint128 = 0x3f53b5d6}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5e23, 0x3f8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5e23, 0x3f8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f8c5e23, 0x0, 0x0, 0x0}, v2_double = {0x3f8c5e23, 0x0}, v16_int8 = {0x23, 0x5e, 0x8c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x5e23, 0x3f8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f8c5e23, 0x0, 0x0, 0x0}, v2_int64 = {0x3f8c5e23, 0x0}, uint128 = 0x3f8c5e23}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.8660254. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562bf5` and is now `0x555555562bfa`. The instruction is 5 bytes long (`e8 86 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 28 of 167, line 72: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bfa <main.main_Next+34>:    movss  DWORD PTR [rip+0x1843da],xmm0        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x1e    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c02     <main.main_Next+42>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0xd8    0xb3    0x5d    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_double = {0x3f5db3d8, 0x0}, v16_int8 = {0xd8, 0xb3, 0x5d, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_int64 = {0x3f5db3d8, 0x0}, uint128 = 0x3f5db3d8}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is 0.8660254.
- **Registers:**  `rip` was `0x555555562bfa` and is now `0x555555562c02`. The instruction is 8 bytes long (`f3 0f 11 05 da 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fdc` were `1e 00 80 3f` and are now `d8 b3 5d 3f`. The lowest byte stands first. As a float that is 0.8660254.

#### Step 29 of 167, line 73: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c02 <main.main_Next+42>:    lea    rdi,[rip+0x17f407]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c09     <main.main_Next+49>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6b0` and is now `0x5555556e2010`. `rip` was `0x555555562c02` and is now `0x555555562c09`. The instruction is 7 bytes long (`48 8d 3d 07 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 167, line 74: `cvtss2sd xmm0, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Next+49>:    cvtss2sd xmm0,DWORD PTR [rip+0x1843c3]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c11     <main.main_Next+57>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xf0    0x41
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x403e0000, 0x0, 0x0}, v2_double = {0x403e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x403e0000, 0x0, 0x0}, v2_int64 = {0x403e000000000000, 0x0}, uint128 = 0x403e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It makes a double (8 bytes) from the float 30. The result is 30. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562c11`. The instruction is 8 bytes long (`f3 0f 5a 05 c3 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 31 of 167, line 75: `cvtss2sd xmm1, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c11 <main.main_Next+57>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843bf]        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c19     <main.main_Next+65>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x00    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fe00000, 0x0, 0x0}, v2_double = {0x3fe0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xe0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fe00000, 0x0, 0x0}, v2_int64 = {0x3fe0000000000000, 0x0}, uint128 = 0x3fe0000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It makes a double (8 bytes) from the float 0.5. The result is 0.5. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c11` and is now `0x555555562c19`. The instruction is 8 bytes long (`f3 0f 5a 0d bf 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd8`: `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 32 of 167, line 76: `cvtss2sd xmm2, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c19 <main.main_Next+65>:    cvtss2sd xmm2,DWORD PTR [rip+0x1843bb]        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0xd8    0xb3    0x5d    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c21     <main.main_Next+73>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0xd8    0xb3    0x5d    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3febb67b, 0x0, 0x0}, v2_double = {0x3febb67b00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x7b, 0xb6, 0xeb, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3febb67b, 0x0, 0x0}, v2_int64 = {0x3febb67b00000000, 0x0}, uint128 = 0x3febb67b00000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It makes a double (8 bytes) from the float 0.8660254. The result is 0.8660254478. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c19` and is now `0x555555562c21`. The instruction is 8 bytes long (`f3 0f 5a 15 bb 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fdc`: `d8 b3 5d 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.8660254.

#### Step 33 of 167, line 77: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Next+73>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c26     <main.main_Next+78>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rip` was `0x555555562c21` and is now `0x555555562c26`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 167, line 78: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+78>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2027     93824993861671       * r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2b     <main.main_Next+83>   gs_base 0x0                0
* r8  0x32               50                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x18`. `rsi` was `0x7fffffffe6e0` and is now `0x7fffffffe6e1`. `rdi` was `0x5555556e2010` and is now `0x7fffffffe6b0`. `r8` was `0x18` and is now `0x32`. `r10` was `0x1010` and is now `0x0`. `r11` was `0x7ffff7c12ac0` and is now `0x0`. `rip` was `0x555555562c26` and is now `0x555555562c2b`. The instruction is 5 bytes long (`e8 55 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 167, line 79: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Next+83>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2f     <main.main_Next+87>   gs_base 0x0                0
  r8  0x32               50                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x5555556e2027`. The processor calculates 0x5555556e2027 + 4 = 0x5555556e202b and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2027` and is now `0x5555556e202b`. `rip` was `0x555555562c2b` and is now `0x555555562c2f`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 167, line 80: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+87>:    lea    rax,[rip+0x17f411]        # 0x5555556e2047
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c36     <main.main_Next+94>   gs_base 0x0                0
  r8  0x32               50                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2047` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2047`. `rip` was `0x555555562c2f` and is now `0x555555562c36`. The instruction is 7 bytes long (`48 8d 05 11 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 167, line 81: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+94>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c39     <main.main_Next+97>   gs_base 0x0                0
  r8  0x32               50                   * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e202b`, with `rax`, which holds `0x5555556e2047`. Secretly it subtracts: 0x5555556e202b − 0x5555556e2047 = -28. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c36` and is now `0x555555562c39`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 167, line 82: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c39 <main.main_Next+97>:    jb     0x555555562bd8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd8     <main.main_Next>    gs_base 0x0                0
  r8  0x32               50                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c39` and is now `0x555555562bd8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 167, line 65: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
* rax 0x42340000         1110704128             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bda     <main.main_Next+2>   gs_base 0x0                0
  r8  0x32               50                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x34    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e202b`. That is the address: `0x5555556e202b`. That is the place that we call `Angles+8`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0x42340000`. Before, `eax` held `0x556e2047`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e2047` and is now `0x42340000`. `rip` was `0x555555562bd8` and is now `0x555555562bda`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202b` (`Angles+8`): `00 00 34 42`. The lowest byte stands first. Reading does not change them. As a number that is `0x42340000`.

#### Step 40 of 167, line 66: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bda <main.main_Next+2>:    mov    DWORD PTR [rip+0x1843f4],eax        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x42340000         1110704128             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be0     <main.main_Next+8>   gs_base 0x0                0
  r8  0x32               50                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x34    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0x42340000`. Before, the memory at `[Now]` held `0x41f00000`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562bda` and is now `0x555555562be0`. The instruction is 6 bytes long (`89 05 f4 43 18 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 f0 41` and are now `00 00 34 42`. The lowest byte stands first. As a number that is `0x42340000`.

#### Step 41 of 167, line 67: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
  rax 0x42340000         1110704128             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be4     <main.main_Next+12>   gs_base 0x0                0
  r8  0x32               50                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x34    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e202b`. That is the address: `0x5555556e202b`. That is the place that we call `Angles+8`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 45. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202b` (`Angles+8`): `00 00 34 42`. The lowest byte stands first. Reading does not change them. As a float that is 45.

#### Step 42 of 167, line 68: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main.main_Next+12>:    call   0x555555562d8a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be9     <main.main_Next+17>   gs_base 0x0                0
  r8  0x32               50                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_double = {0x3f3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f3504f3, 0x0}, uint128 = 0x3f3504f3}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x7b21, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7b21, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f667b21, 0x0, 0x0, 0x0}, v2_double = {0x3f667b21, 0x0}, v16_int8 = {0x21, 0x7b, 0x66, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x7b21, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f667b21, 0x0, 0x0, 0x0}, v2_int64 = {0x3f667b21, 0x0}, uint128 = 0x3f667b21}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe9e7, 0x3f1d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe9e7, 0x3f1d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f1de9e7, 0x0, 0x0, 0x0}, v2_double = {0x3f1de9e7, 0x0}, v16_int8 = {0xe7, 0xe9, 0x1d, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe9e7, 0x3f1d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f1de9e7, 0x0, 0x0, 0x0}, v2_int64 = {0x3f1de9e7, 0x0}, uint128 = 0x3f1de9e7}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.7071068. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x42340000` and is now `0x0`. `rip` was `0x555555562be4` and is now `0x555555562be9`. The instruction is 5 bytes long (`e8 a1 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 167, line 69: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562be9 <main.main_Next+17>:    movss  DWORD PTR [rip+0x1843e7],xmm0        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf1     <main.main_Next+25>   gs_base 0x0                0
  r8  0x32               50                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0xf3    0x04    0x35    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_double = {0x3f3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f3504f3, 0x0}, uint128 = 0x3f3504f3}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is 0.7071068.
- **Registers:**  `rip` was `0x555555562be9` and is now `0x555555562bf1`. The instruction is 8 bytes long (`f3 0f 11 05 e7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd8` were `00 00 00 3f` and are now `f3 04 35 3f`. The lowest byte stands first. As a float that is 0.7071068.

#### Step 44 of 167, line 70: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf5     <main.main_Next+29>   gs_base 0x0                0
  r8  0x32               50                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x34    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e202b`. That is the address: `0x5555556e202b`. That is the place that we call `Angles+8`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 45. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf5`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202b` (`Angles+8`): `00 00 34 42`. The lowest byte stands first. Reading does not change them. As a float that is 45.

#### Step 45 of 167, line 71: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x555555562bf5 <main.main_Next+29>:    call   0x555555562d80 <Cosine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bfa     <main.main_Next+34>   gs_base 0x0                0
  r8  0x32               50                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_double = {0x3f3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f3504f3, 0x0}, uint128 = 0x3f3504f3}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.7071068. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562bf5` and is now `0x555555562bfa`. The instruction is 5 bytes long (`e8 86 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 167, line 72: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bfa <main.main_Next+34>:    movss  DWORD PTR [rip+0x1843da],xmm0        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0xd8    0xb3    0x5d    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c02     <main.main_Next+42>   gs_base 0x0                0
  r8  0x32               50                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0xf3    0x04    0x35    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_double = {0x3f3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f3504f3, 0x0}, uint128 = 0x3f3504f3}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is 0.7071068.
- **Registers:**  `rip` was `0x555555562bfa` and is now `0x555555562c02`. The instruction is 8 bytes long (`f3 0f 11 05 da 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fdc` were `d8 b3 5d 3f` and are now `f3 04 35 3f`. The lowest byte stands first. As a float that is 0.7071068.

#### Step 47 of 167, line 73: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c02 <main.main_Next+42>:    lea    rdi,[rip+0x17f407]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c09     <main.main_Next+49>   gs_base 0x0                0
  r8  0x32               50                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6b0` and is now `0x5555556e2010`. `rip` was `0x555555562c02` and is now `0x555555562c09`. The instruction is 7 bytes long (`48 8d 3d 07 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 167, line 74: `cvtss2sd xmm0, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Next+49>:    cvtss2sd xmm0,DWORD PTR [rip+0x1843c3]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c11     <main.main_Next+57>   gs_base 0x0                0
  r8  0x32               50                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x34    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4046, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4046, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40468000, 0x0, 0x0}, v2_double = {0x4046800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x46, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4046, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40468000, 0x0, 0x0}, v2_int64 = {0x4046800000000000, 0x0}, uint128 = 0x4046800000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It makes a double (8 bytes) from the float 45. The result is 45. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562c11`. The instruction is 8 bytes long (`f3 0f 5a 05 c3 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 34 42`. The lowest byte stands first. Reading does not change them. As a float that is 45.

#### Step 49 of 167, line 75: `cvtss2sd xmm1, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c11 <main.main_Next+57>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843bf]        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0xf3    0x04    0x35    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c19     <main.main_Next+65>   gs_base 0x0                0
  r8  0x32               50                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0xf3    0x04    0x35    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_double = {0x3fe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_int64 = {0x3fe6a09e60000000, 0x0}, uint128 = 0x3fe6a09e60000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It makes a double (8 bytes) from the float 0.7071068. The result is 0.7071067691. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c11` and is now `0x555555562c19`. The instruction is 8 bytes long (`f3 0f 5a 0d bf 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd8`: `f3 04 35 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.7071068.

#### Step 50 of 167, line 76: `cvtss2sd xmm2, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c19 <main.main_Next+65>:    cvtss2sd xmm2,DWORD PTR [rip+0x1843bb]        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0xf3    0x04    0x35    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c21     <main.main_Next+73>   gs_base 0x0                0
  r8  0x32               50                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0xf3    0x04    0x35    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_double = {0x3fe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_int64 = {0x3fe6a09e60000000, 0x0}, uint128 = 0x3fe6a09e60000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It makes a double (8 bytes) from the float 0.7071068. The result is 0.7071067691. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c19` and is now `0x555555562c21`. The instruction is 8 bytes long (`f3 0f 5a 15 bb 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fdc`: `f3 04 35 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.7071068.

#### Step 51 of 167, line 77: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Next+73>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c26     <main.main_Next+78>   gs_base 0x0                0
  r8  0x32               50                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rip` was `0x555555562c21` and is now `0x555555562c26`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 167, line 78: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+78>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202b     93824993861675         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2b     <main.main_Next+83>   gs_base 0x0                0
* r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x18`. `rdi` was `0x5555556e2010` and is now `0x7fffffffe6b0`. `r8` was `0x32` and is now `0x30`. `rip` was `0x555555562c26` and is now `0x555555562c2b`. The instruction is 5 bytes long (`e8 55 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 167, line 79: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Next+83>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2f     <main.main_Next+87>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x5555556e202b`. The processor calculates 0x5555556e202b + 4 = 0x5555556e202f and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e202b` and is now `0x5555556e202f`. `rip` was `0x555555562c2b` and is now `0x555555562c2f`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 167, line 80: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+87>:    lea    rax,[rip+0x17f411]        # 0x5555556e2047
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c36     <main.main_Next+94>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2047` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2047`. `rip` was `0x555555562c2f` and is now `0x555555562c36`. The instruction is 7 bytes long (`48 8d 05 11 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 167, line 81: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+94>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c39     <main.main_Next+97>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e202f`, with `rax`, which holds `0x5555556e2047`. Secretly it subtracts: 0x5555556e202f − 0x5555556e2047 = -24. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c36` and is now `0x555555562c39`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 167, line 82: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c39 <main.main_Next+97>:    jb     0x555555562bd8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd8     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c39` and is now `0x555555562bd8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 167, line 65: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
* rax 0x42700000         1114636288             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bda     <main.main_Next+2>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0x70    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e202f`. That is the address: `0x5555556e202f`. That is the place that we call `Angles+12`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0x42700000`. Before, `eax` held `0x556e2047`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e2047` and is now `0x42700000`. `rip` was `0x555555562bd8` and is now `0x555555562bda`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202f` (`Angles+12`): `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a number that is `0x42700000`.

#### Step 58 of 167, line 66: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bda <main.main_Next+2>:    mov    DWORD PTR [rip+0x1843f4],eax        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
  rax 0x42700000         1114636288             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be0     <main.main_Next+8>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x70    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0x42700000`. Before, the memory at `[Now]` held `0x42340000`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562bda` and is now `0x555555562be0`. The instruction is 6 bytes long (`89 05 f4 43 18 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 34 42` and are now `00 00 70 42`. The lowest byte stands first. As a number that is `0x42700000`.

#### Step 59 of 167, line 67: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x42700000         1114636288             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be4     <main.main_Next+12>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0x70    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e202f`. That is the address: `0x5555556e202f`. That is the place that we call `Angles+12`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 60. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202f` (`Angles+12`): `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 60 of 167, line 68: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main.main_Next+12>:    call   0x555555562d8a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be9     <main.main_Next+17>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_double = {0x3f5db3d8, 0x0}, v16_int8 = {0xd8, 0xb3, 0x5d, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_int64 = {0x3f5db3d8, 0x0}, uint128 = 0x3f5db3d8}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xb5d6, 0x3f53, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb5d6, 0x3f53, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f53b5d6, 0x0, 0x0, 0x0}, v2_double = {0x3f53b5d6, 0x0}, v16_int8 = {0xd6, 0xb5, 0x53, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xb5d6, 0x3f53, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f53b5d6, 0x0, 0x0, 0x0}, v2_int64 = {0x3f53b5d6, 0x0}, uint128 = 0x3f53b5d6}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5e23, 0x3f8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5e23, 0x3f8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f8c5e23, 0x0, 0x0, 0x0}, v2_double = {0x3f8c5e23, 0x0}, v16_int8 = {0x23, 0x5e, 0x8c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x5e23, 0x3f8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f8c5e23, 0x0, 0x0, 0x0}, v2_int64 = {0x3f8c5e23, 0x0}, uint128 = 0x3f8c5e23}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.8660254. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x42700000` and is now `0x0`. `rip` was `0x555555562be4` and is now `0x555555562be9`. The instruction is 5 bytes long (`e8 a1 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 167, line 69: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562be9 <main.main_Next+17>:    movss  DWORD PTR [rip+0x1843e7],xmm0        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0xf3    0x04    0x35    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf1     <main.main_Next+25>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0xd8    0xb3    0x5d    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_double = {0x3f5db3d8, 0x0}, v16_int8 = {0xd8, 0xb3, 0x5d, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_int64 = {0x3f5db3d8, 0x0}, uint128 = 0x3f5db3d8}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is 0.8660254.
- **Registers:**  `rip` was `0x555555562be9` and is now `0x555555562bf1`. The instruction is 8 bytes long (`f3 0f 11 05 e7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd8` were `f3 04 35 3f` and are now `d8 b3 5d 3f`. The lowest byte stands first. As a float that is 0.8660254.

#### Step 62 of 167, line 70: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf5     <main.main_Next+29>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0x70    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e202f`. That is the address: `0x5555556e202f`. That is the place that we call `Angles+12`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 60. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf5`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202f` (`Angles+12`): `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 63 of 167, line 71: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x555555562bf5 <main.main_Next+29>:    call   0x555555562d80 <Cosine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bfa     <main.main_Next+34>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x7645, 0x3f74, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7645, 0x3f74, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f747645, 0x0, 0x0, 0x0}, v2_double = {0x3f747645, 0x0}, v16_int8 = {0x45, 0x76, 0x74, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x7645, 0x3f74, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f747645, 0x0, 0x0, 0x0}, v2_int64 = {0x3f747645, 0x0}, uint128 = 0x3f747645}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5e23, 0x3e8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5e23, 0x3e8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e8c5e23, 0x0, 0x0, 0x0}, v2_double = {0x3e8c5e23, 0x0}, v16_int8 = {0x23, 0x5e, 0x8c, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x5e23, 0x3e8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e8c5e23, 0x0, 0x0, 0x0}, v2_int64 = {0x3e8c5e23, 0x0}, uint128 = 0x3e8c5e23}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.5. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562bf5` and is now `0x555555562bfa`. The instruction is 5 bytes long (`e8 86 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 167, line 72: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bfa <main.main_Next+34>:    movss  DWORD PTR [rip+0x1843da],xmm0        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0xf3    0x04    0x35    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c02     <main.main_Next+42>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x00    0x00    0x00    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is 0.5.
- **Registers:**  `rip` was `0x555555562bfa` and is now `0x555555562c02`. The instruction is 8 bytes long (`f3 0f 11 05 da 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fdc` were `f3 04 35 3f` and are now `00 00 00 3f`. The lowest byte stands first. As a float that is 0.5.

#### Step 65 of 167, line 73: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c02 <main.main_Next+42>:    lea    rdi,[rip+0x17f407]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c09     <main.main_Next+49>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6b0` and is now `0x5555556e2010`. `rip` was `0x555555562c02` and is now `0x555555562c09`. The instruction is 7 bytes long (`48 8d 3d 07 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 167, line 74: `cvtss2sd xmm0, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Next+49>:    cvtss2sd xmm0,DWORD PTR [rip+0x1843c3]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c11     <main.main_Next+57>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x70    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x404e0000, 0x0, 0x0}, v2_double = {0x404e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x4e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x404e0000, 0x0, 0x0}, v2_int64 = {0x404e000000000000, 0x0}, uint128 = 0x404e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It makes a double (8 bytes) from the float 60. The result is 60. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562c11`. The instruction is 8 bytes long (`f3 0f 5a 05 c3 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 67 of 167, line 75: `cvtss2sd xmm1, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c11 <main.main_Next+57>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843bf]        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0xd8    0xb3    0x5d    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c19     <main.main_Next+65>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0xd8    0xb3    0x5d    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3febb67b, 0x0, 0x0}, v2_double = {0x3febb67b00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x7b, 0xb6, 0xeb, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3febb67b, 0x0, 0x0}, v2_int64 = {0x3febb67b00000000, 0x0}, uint128 = 0x3febb67b00000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It makes a double (8 bytes) from the float 0.8660254. The result is 0.8660254478. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c11` and is now `0x555555562c19`. The instruction is 8 bytes long (`f3 0f 5a 0d bf 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd8`: `d8 b3 5d 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.8660254.

#### Step 68 of 167, line 76: `cvtss2sd xmm2, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c19 <main.main_Next+65>:    cvtss2sd xmm2,DWORD PTR [rip+0x1843bb]        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c21     <main.main_Next+73>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x00    0x00    0x00    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fe00000, 0x0, 0x0}, v2_double = {0x3fe0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xe0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fe00000, 0x0, 0x0}, v2_int64 = {0x3fe0000000000000, 0x0}, uint128 = 0x3fe0000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It makes a double (8 bytes) from the float 0.5. The result is 0.5. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c19` and is now `0x555555562c21`. The instruction is 8 bytes long (`f3 0f 5a 15 bb 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fdc`: `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 69 of 167, line 77: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Next+73>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c26     <main.main_Next+78>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rip` was `0x555555562c21` and is now `0x555555562c26`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 167, line 78: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+78>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e202f     93824993861679         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2b     <main.main_Next+83>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x18`. `rdi` was `0x5555556e2010` and is now `0x7fffffffe6b0`. `rip` was `0x555555562c26` and is now `0x555555562c2b`. The instruction is 5 bytes long (`e8 55 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 71 of 167, line 79: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Next+83>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2f     <main.main_Next+87>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x5555556e202f`. The processor calculates 0x5555556e202f + 4 = 0x5555556e2033 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e202f` and is now `0x5555556e2033`. `rip` was `0x555555562c2b` and is now `0x555555562c2f`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 167, line 80: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+87>:    lea    rax,[rip+0x17f411]        # 0x5555556e2047
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c36     <main.main_Next+94>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2047` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2047`. `rip` was `0x555555562c2f` and is now `0x555555562c36`. The instruction is 7 bytes long (`48 8d 05 11 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 167, line 81: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+94>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c39     <main.main_Next+97>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2033`, with `rax`, which holds `0x5555556e2047`. Secretly it subtracts: 0x5555556e2033 − 0x5555556e2047 = -20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c36` and is now `0x555555562c39`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 167, line 82: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c39 <main.main_Next+97>:    jb     0x555555562bd8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd8     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c39` and is now `0x555555562bd8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 167, line 65: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
* rax 0x42b40000         1119092736             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bda     <main.main_Next+2>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x00    0x00    0xb4    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2033`. That is the address: `0x5555556e2033`. That is the place that we call `Angles+16`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0x42b40000`. Before, `eax` held `0x556e2047`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e2047` and is now `0x42b40000`. `rip` was `0x555555562bd8` and is now `0x555555562bda`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Angles+16`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a number that is `0x42b40000`.

#### Step 76 of 167, line 66: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bda <main.main_Next+2>:    mov    DWORD PTR [rip+0x1843f4],eax        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x42b40000         1119092736             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be0     <main.main_Next+8>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xb4    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0x42b40000`. Before, the memory at `[Now]` held `0x42700000`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562bda` and is now `0x555555562be0`. The instruction is 6 bytes long (`89 05 f4 43 18 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 70 42` and are now `00 00 b4 42`. The lowest byte stands first. As a number that is `0x42b40000`.

#### Step 77 of 167, line 67: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x42b40000         1119092736             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be4     <main.main_Next+12>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x00    0x00    0xb4    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2033`. That is the address: `0x5555556e2033`. That is the place that we call `Angles+16`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Angles+16`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 78 of 167, line 68: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main.main_Next+12>:    call   0x555555562d8a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be9     <main.main_Next+17>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x401de9e7, 0x0, 0x0, 0x0}, v2_double = {0x401de9e7, 0x0}, v16_int8 = {0xe7, 0xe9, 0x1d, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x401de9e7, 0x0, 0x0, 0x0}, v2_int64 = {0x401de9e7, 0x0}, uint128 = 0x401de9e7}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 1.000004. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x42b40000` and is now `0x0`. `rip` was `0x555555562be4` and is now `0x555555562be9`. The instruction is 5 bytes long (`e8 a1 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 79 of 167, line 69: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562be9 <main.main_Next+17>:    movss  DWORD PTR [rip+0x1843e7],xmm0        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0xd8    0xb3    0x5d    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf1     <main.main_Next+25>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x1e    0x00    0x80    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is 1.000004.
- **Registers:**  `rip` was `0x555555562be9` and is now `0x555555562bf1`. The instruction is 8 bytes long (`f3 0f 11 05 e7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd8` were `d8 b3 5d 3f` and are now `1e 00 80 3f`. The lowest byte stands first. As a float that is 1.000004.

#### Step 80 of 167, line 70: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf5     <main.main_Next+29>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x00    0x00    0xb4    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2033`. That is the address: `0x5555556e2033`. That is the place that we call `Angles+16`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf5`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Angles+16`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 81 of 167, line 71: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x555555562bf5 <main.main_Next+29>:    call   0x555555562d80 <Cosine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bfa     <main.main_Next+34>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562bf5` and is now `0x555555562bfa`. The instruction is 5 bytes long (`e8 86 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 82 of 167, line 72: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bfa <main.main_Next+34>:    movss  DWORD PTR [rip+0x1843da],xmm0        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c02     <main.main_Next+42>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is 0.
- **Registers:**  `rip` was `0x555555562bfa` and is now `0x555555562c02`. The instruction is 8 bytes long (`f3 0f 11 05 da 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fdc` were `00 00 00 3f` and are now `00 00 00 00`. The lowest byte stands first. As a float that is 0.

#### Step 83 of 167, line 73: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c02 <main.main_Next+42>:    lea    rdi,[rip+0x17f407]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c09     <main.main_Next+49>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6b0` and is now `0x5555556e2010`. `rip` was `0x555555562c02` and is now `0x555555562c09`. The instruction is 7 bytes long (`48 8d 3d 07 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 167, line 74: `cvtss2sd xmm0, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Next+49>:    cvtss2sd xmm0,DWORD PTR [rip+0x1843c3]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c11     <main.main_Next+57>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xb4    0x42
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4056, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4056, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40568000, 0x0, 0x0}, v2_double = {0x4056800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x56, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4056, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40568000, 0x0, 0x0}, v2_int64 = {0x4056800000000000, 0x0}, uint128 = 0x4056800000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It makes a double (8 bytes) from the float 90. The result is 90. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562c11`. The instruction is 8 bytes long (`f3 0f 5a 05 c3 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 85 of 167, line 75: `cvtss2sd xmm1, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c11 <main.main_Next+57>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843bf]        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x1e    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c19     <main.main_Next+65>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x1e    0x00    0x80    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0x3ff00003, 0x0, 0x0}, v2_double = {0x3ff00003c0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0x3, 0x0, 0xf0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0x3ff00003, 0x0, 0x0}, v2_int64 = {0x3ff00003c0000000, 0x0}, uint128 = 0x3ff00003c0000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It makes a double (8 bytes) from the float 1.000004. The result is 1.000003576. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c11` and is now `0x555555562c19`. The instruction is 8 bytes long (`f3 0f 5a 0d bf 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd8`: `1e 00 80 3f`. The lowest byte stands first. Reading does not change them. As a float that is 1.000004.

#### Step 86 of 167, line 76: `cvtss2sd xmm2, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c19 <main.main_Next+65>:    cvtss2sd xmm2,DWORD PTR [rip+0x1843bb]        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c21     <main.main_Next+73>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c19` and is now `0x555555562c21`. The instruction is 8 bytes long (`f3 0f 5a 15 bb 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fdc`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 87 of 167, line 77: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Next+73>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c26     <main.main_Next+78>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rip` was `0x555555562c21` and is now `0x555555562c26`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 167, line 78: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+78>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2033     93824993861683         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2b     <main.main_Next+83>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x18`. `rdi` was `0x5555556e2010` and is now `0x7fffffffe6b0`. `rip` was `0x555555562c26` and is now `0x555555562c2b`. The instruction is 5 bytes long (`e8 55 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 89 of 167, line 79: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Next+83>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2f     <main.main_Next+87>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x5555556e2033`. The processor calculates 0x5555556e2033 + 4 = 0x5555556e2037 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2033` and is now `0x5555556e2037`. `rip` was `0x555555562c2b` and is now `0x555555562c2f`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 167, line 80: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+87>:    lea    rax,[rip+0x17f411]        # 0x5555556e2047
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c36     <main.main_Next+94>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2047` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2047`. `rip` was `0x555555562c2f` and is now `0x555555562c36`. The instruction is 7 bytes long (`48 8d 05 11 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 167, line 81: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+94>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c39     <main.main_Next+97>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2037`, with `rax`, which holds `0x5555556e2047`. Secretly it subtracts: 0x5555556e2037 − 0x5555556e2047 = -16. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c36` and is now `0x555555562c39`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 167, line 82: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c39 <main.main_Next+97>:    jb     0x555555562bd8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd8     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c39` and is now `0x555555562bd8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 167, line 65: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2037
0x5555556e2037:    0x00    0x00    0x07    0x43
(gdb) stepi
(gdb) info registers
* rax 0x43070000         1124532224             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bda     <main.main_Next+2>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2037
0x5555556e2037:    0x00    0x00    0x07    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2037`. That is the address: `0x5555556e2037`. That is the place that we call `Angles+20`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0x43070000`. Before, `eax` held `0x556e2047`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e2047` and is now `0x43070000`. `rip` was `0x555555562bd8` and is now `0x555555562bda`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2037` (`Angles+20`): `00 00 07 43`. The lowest byte stands first. Reading does not change them. As a number that is `0x43070000`.

#### Step 94 of 167, line 66: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bda <main.main_Next+2>:    mov    DWORD PTR [rip+0x1843f4],eax        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x43070000         1124532224             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be0     <main.main_Next+8>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x07    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0x43070000`. Before, the memory at `[Now]` held `0x42b40000`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562bda` and is now `0x555555562be0`. The instruction is 6 bytes long (`89 05 f4 43 18 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 b4 42` and are now `00 00 07 43`. The lowest byte stands first. As a number that is `0x43070000`.

#### Step 95 of 167, line 67: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2037
0x5555556e2037:    0x00    0x00    0x07    0x43
(gdb) stepi
(gdb) info registers
  rax 0x43070000         1124532224             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be4     <main.main_Next+12>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2037
0x5555556e2037:    0x00    0x00    0x07    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43070000, 0x0, 0x0, 0x0}, v2_double = {0x43070000, 0x0}, v16_int8 = {0x0, 0x0, 0x7, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43070000, 0x0, 0x0, 0x0}, v2_int64 = {0x43070000, 0x0}, uint128 = 0x43070000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2037`. That is the address: `0x5555556e2037`. That is the place that we call `Angles+20`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 135. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2037` (`Angles+20`): `00 00 07 43`. The lowest byte stands first. Reading does not change them. As a float that is 135.

#### Step 96 of 167, line 68: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main.main_Next+12>:    call   0x555555562d8a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be9     <main.main_Next+17>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_double = {0x3f3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f3504f3, 0x0}, uint128 = 0x3f3504f3}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x7b21, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7b21, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f667b21, 0x0, 0x0, 0x0}, v2_double = {0x3f667b21, 0x0}, v16_int8 = {0x21, 0x7b, 0x66, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x7b21, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f667b21, 0x0, 0x0, 0x0}, v2_int64 = {0x3f667b21, 0x0}, uint128 = 0x3f667b21}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe9e7, 0x3f1d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe9e7, 0x3f1d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f1de9e7, 0x0, 0x0, 0x0}, v2_double = {0x3f1de9e7, 0x0}, v16_int8 = {0xe7, 0xe9, 0x1d, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe9e7, 0x3f1d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f1de9e7, 0x0, 0x0, 0x0}, v2_int64 = {0x3f1de9e7, 0x0}, uint128 = 0x3f1de9e7}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.7071068. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x43070000` and is now `0x0`. `rip` was `0x555555562be4` and is now `0x555555562be9`. The instruction is 5 bytes long (`e8 a1 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 97 of 167, line 69: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562be9 <main.main_Next+17>:    movss  DWORD PTR [rip+0x1843e7],xmm0        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x1e    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf1     <main.main_Next+25>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0xf3    0x04    0x35    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_double = {0x3f3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f3504f3, 0x0}, uint128 = 0x3f3504f3}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is 0.7071068.
- **Registers:**  `rip` was `0x555555562be9` and is now `0x555555562bf1`. The instruction is 8 bytes long (`f3 0f 11 05 e7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd8` were `1e 00 80 3f` and are now `f3 04 35 3f`. The lowest byte stands first. As a float that is 0.7071068.

#### Step 98 of 167, line 70: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2037
0x5555556e2037:    0x00    0x00    0x07    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf5     <main.main_Next+29>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2037
0x5555556e2037:    0x00    0x00    0x07    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43070000, 0x0, 0x0, 0x0}, v2_double = {0x43070000, 0x0}, v16_int8 = {0x0, 0x0, 0x7, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43070000, 0x0, 0x0, 0x0}, v2_int64 = {0x43070000, 0x0}, uint128 = 0x43070000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2037`. That is the address: `0x5555556e2037`. That is the place that we call `Angles+20`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 135. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf5`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2037` (`Angles+20`): `00 00 07 43`. The lowest byte stands first. Reading does not change them. As a float that is 135.

#### Step 99 of 167, line 71: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x555555562bf5 <main.main_Next+29>:    call   0x555555562d80 <Cosine>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bfa     <main.main_Next+34>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x203              [ CF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf3504f3, 0x0, 0x0, 0x0}, v2_double = {0xbf3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0xbf3504f3, 0x0}, uint128 = 0xbf3504f3}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: -0.7071068. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555562bf5` and is now `0x555555562bfa`. The instruction is 5 bytes long (`e8 86 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 100 of 167, line 72: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bfa <main.main_Next+34>:    movss  DWORD PTR [rip+0x1843da],xmm0        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c02     <main.main_Next+42>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0xf3    0x04    0x35    0xbf
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf3504f3, 0x0, 0x0, 0x0}, v2_double = {0xbf3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0xbf3504f3, 0x0}, uint128 = 0xbf3504f3}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is -0.7071068.
- **Registers:**  `rip` was `0x555555562bfa` and is now `0x555555562c02`. The instruction is 8 bytes long (`f3 0f 11 05 da 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fdc` were `00 00 00 00` and are now `f3 04 35 bf`. The lowest byte stands first. As a float that is -0.7071068.

#### Step 101 of 167, line 73: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c02 <main.main_Next+42>:    lea    rdi,[rip+0x17f407]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c09     <main.main_Next+49>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6b0` and is now `0x5555556e2010`. `rip` was `0x555555562c02` and is now `0x555555562c09`. The instruction is 7 bytes long (`48 8d 3d 07 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 167, line 74: `cvtss2sd xmm0, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Next+49>:    cvtss2sd xmm0,DWORD PTR [rip+0x1843c3]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x07    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c11     <main.main_Next+57>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x07    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0xe000, 0x4060, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xe000, 0x4060, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x4060e000, 0x0, 0x0}, v2_double = {0x4060e00000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xe0, 0x60, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xe000, 0x4060, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x4060e000, 0x0, 0x0}, v2_int64 = {0x4060e00000000000, 0x0}, uint128 = 0x4060e00000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It makes a double (8 bytes) from the float 135. The result is 135. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562c11`. The instruction is 8 bytes long (`f3 0f 5a 05 c3 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 07 43`. The lowest byte stands first. Reading does not change them. As a float that is 135.

#### Step 103 of 167, line 75: `cvtss2sd xmm1, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c11 <main.main_Next+57>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843bf]        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0xf3    0x04    0x35    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c19     <main.main_Next+65>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0xf3    0x04    0x35    0x3f
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_double = {0x3fe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_int64 = {0x3fe6a09e60000000, 0x0}, uint128 = 0x3fe6a09e60000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It makes a double (8 bytes) from the float 0.7071068. The result is 0.7071067691. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c11` and is now `0x555555562c19`. The instruction is 8 bytes long (`f3 0f 5a 0d bf 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd8`: `f3 04 35 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.7071068.

#### Step 104 of 167, line 76: `cvtss2sd xmm2, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c19 <main.main_Next+65>:    cvtss2sd xmm2,DWORD PTR [rip+0x1843bb]        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0xf3    0x04    0x35    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c21     <main.main_Next+73>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0xf3    0x04    0x35    0xbf
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0xbfe6a09e, 0x0, 0x0}, v2_double = {0xbfe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0xbfe6a09e, 0x0, 0x0}, v2_int64 = {0xbfe6a09e60000000, 0x0}, uint128 = 0xbfe6a09e60000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It makes a double (8 bytes) from the float -0.7071068. The result is -0.7071067691. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c19` and is now `0x555555562c21`. The instruction is 8 bytes long (`f3 0f 5a 15 bb 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fdc`: `f3 04 35 bf`. The lowest byte stands first. Reading does not change them. As a float that is -0.7071068.

#### Step 105 of 167, line 77: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Next+73>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c26     <main.main_Next+78>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `1`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x3`. `rip` was `0x555555562c21` and is now `0x555555562c26`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 167, line 78: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+78>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2037     93824993861687         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2b     <main.main_Next+83>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x18`. `rdi` was `0x5555556e2010` and is now `0x7fffffffe6b0`. `rip` was `0x555555562c26` and is now `0x555555562c2b`. The instruction is 5 bytes long (`e8 55 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 167, line 79: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Next+83>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2f     <main.main_Next+87>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x5555556e2037`. The processor calculates 0x5555556e2037 + 4 = 0x5555556e203b and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2037` and is now `0x5555556e203b`. `rip` was `0x555555562c2b` and is now `0x555555562c2f`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 167, line 80: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+87>:    lea    rax,[rip+0x17f411]        # 0x5555556e2047
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c36     <main.main_Next+94>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2047` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2047`. `rip` was `0x555555562c2f` and is now `0x555555562c36`. The instruction is 7 bytes long (`48 8d 05 11 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 167, line 81: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+94>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c39     <main.main_Next+97>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e203b`, with `rax`, which holds `0x5555556e2047`. Secretly it subtracts: 0x5555556e203b − 0x5555556e2047 = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c36` and is now `0x555555562c39`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 167, line 82: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c39 <main.main_Next+97>:    jb     0x555555562bd8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd8     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c39` and is now `0x555555562bd8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 167, line 65: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e203b
0x5555556e203b:    0x00    0x00    0x34    0x43
(gdb) stepi
(gdb) info registers
* rax 0x43340000         1127481344             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bda     <main.main_Next+2>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e203b
0x5555556e203b:    0x00    0x00    0x34    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e203b`. That is the address: `0x5555556e203b`. That is the place that we call `Angles+24`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0x43340000`. Before, `eax` held `0x556e2047`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e2047` and is now `0x43340000`. `rip` was `0x555555562bd8` and is now `0x555555562bda`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e203b` (`Angles+24`): `00 00 34 43`. The lowest byte stands first. Reading does not change them. As a number that is `0x43340000`.

#### Step 112 of 167, line 66: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bda <main.main_Next+2>:    mov    DWORD PTR [rip+0x1843f4],eax        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x07    0x43
(gdb) stepi
(gdb) info registers
  rax 0x43340000         1127481344             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be0     <main.main_Next+8>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x34    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0x43340000`. Before, the memory at `[Now]` held `0x43070000`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562bda` and is now `0x555555562be0`. The instruction is 6 bytes long (`89 05 f4 43 18 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 07 43` and are now `00 00 34 43`. The lowest byte stands first. As a number that is `0x43340000`.

#### Step 113 of 167, line 67: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e203b
0x5555556e203b:    0x00    0x00    0x34    0x43
(gdb) stepi
(gdb) info registers
  rax 0x43340000         1127481344             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be4     <main.main_Next+12>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e203b
0x5555556e203b:    0x00    0x00    0x34    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e203b`. That is the address: `0x5555556e203b`. That is the place that we call `Angles+24`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 180. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e203b` (`Angles+24`): `00 00 34 43`. The lowest byte stands first. Reading does not change them. As a float that is 180.

#### Step 114 of 167, line 68: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main.main_Next+12>:    call   0x555555562d8a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be9     <main.main_Next+17>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x43340000` and is now `0x0`. `rip` was `0x555555562be4` and is now `0x555555562be9`. The instruction is 5 bytes long (`e8 a1 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 115 of 167, line 69: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562be9 <main.main_Next+17>:    movss  DWORD PTR [rip+0x1843e7],xmm0        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0xf3    0x04    0x35    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf1     <main.main_Next+25>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is 0.
- **Registers:**  `rip` was `0x555555562be9` and is now `0x555555562bf1`. The instruction is 8 bytes long (`f3 0f 11 05 e7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd8` were `f3 04 35 3f` and are now `00 00 00 00`. The lowest byte stands first. As a float that is 0.

#### Step 116 of 167, line 70: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e203b
0x5555556e203b:    0x00    0x00    0x34    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf5     <main.main_Next+29>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e203b
0x5555556e203b:    0x00    0x00    0x34    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e203b`. That is the address: `0x5555556e203b`. That is the place that we call `Angles+24`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 180. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf5`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e203b` (`Angles+24`): `00 00 34 43`. The lowest byte stands first. Reading does not change them. As a float that is 180.

#### Step 117 of 167, line 71: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x555555562bf5 <main.main_Next+29>:    call   0x555555562d80 <Cosine>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bfa     <main.main_Next+34>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x242              [ ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf80001e, 0x0, 0x0, 0x0}, v2_double = {0xbf80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf80001e, 0x0, 0x0, 0x0}, v2_int64 = {0xbf80001e, 0x0}, uint128 = 0xbf80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x401de9e7, 0x0, 0x0, 0x0}, v2_double = {0x401de9e7, 0x0}, v16_int8 = {0xe7, 0xe9, 0x1d, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x401de9e7, 0x0, 0x0, 0x0}, v2_int64 = {0x401de9e7, 0x0}, uint128 = 0x401de9e7}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: -1.000004. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555562bf5` and is now `0x555555562bfa`. The instruction is 5 bytes long (`e8 86 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 118 of 167, line 72: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bfa <main.main_Next+34>:    movss  DWORD PTR [rip+0x1843da],xmm0        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0xf3    0x04    0x35    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c02     <main.main_Next+42>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x1e    0x00    0x80    0xbf
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf80001e, 0x0, 0x0, 0x0}, v2_double = {0xbf80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf80001e, 0x0, 0x0, 0x0}, v2_int64 = {0xbf80001e, 0x0}, uint128 = 0xbf80001e}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is -1.000004.
- **Registers:**  `rip` was `0x555555562bfa` and is now `0x555555562c02`. The instruction is 8 bytes long (`f3 0f 11 05 da 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fdc` were `f3 04 35 bf` and are now `1e 00 80 bf`. The lowest byte stands first. As a float that is -1.000004.

#### Step 119 of 167, line 73: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c02 <main.main_Next+42>:    lea    rdi,[rip+0x17f407]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c09     <main.main_Next+49>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6b0` and is now `0x5555556e2010`. `rip` was `0x555555562c02` and is now `0x555555562c09`. The instruction is 7 bytes long (`48 8d 3d 07 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 167, line 74: `cvtss2sd xmm0, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Next+49>:    cvtss2sd xmm0,DWORD PTR [rip+0x1843c3]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x34    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c11     <main.main_Next+57>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x34    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40668000, 0x0, 0x0}, v2_double = {0x4066800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x66, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40668000, 0x0, 0x0}, v2_int64 = {0x4066800000000000, 0x0}, uint128 = 0x4066800000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It makes a double (8 bytes) from the float 180. The result is 180. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562c11`. The instruction is 8 bytes long (`f3 0f 5a 05 c3 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 34 43`. The lowest byte stands first. Reading does not change them. As a float that is 180.

#### Step 121 of 167, line 75: `cvtss2sd xmm1, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c11 <main.main_Next+57>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843bf]        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c19     <main.main_Next+65>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c11` and is now `0x555555562c19`. The instruction is 8 bytes long (`f3 0f 5a 0d bf 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 122 of 167, line 76: `cvtss2sd xmm2, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c19 <main.main_Next+65>:    cvtss2sd xmm2,DWORD PTR [rip+0x1843bb]        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x1e    0x00    0x80    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c21     <main.main_Next+73>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x1e    0x00    0x80    0xbf
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc000, 0x3, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0x3, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0xbff00003, 0x0, 0x0}, v2_double = {0xbff00003c0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0x3, 0x0, 0xf0, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc000, 0x3, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0xbff00003, 0x0, 0x0}, v2_int64 = {0xbff00003c0000000, 0x0}, uint128 = 0xbff00003c0000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It makes a double (8 bytes) from the float -1.000004. The result is -1.000003576. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c19` and is now `0x555555562c21`. The instruction is 8 bytes long (`f3 0f 5a 15 bb 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fdc`: `1e 00 80 bf`. The lowest byte stands first. Reading does not change them. As a float that is -1.000004.

#### Step 123 of 167, line 77: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Next+73>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c26     <main.main_Next+78>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `1`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x3`. `rip` was `0x555555562c21` and is now `0x555555562c26`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 167, line 78: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+78>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203b     93824993861691         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2b     <main.main_Next+83>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x18`. `rdi` was `0x5555556e2010` and is now `0x7fffffffe6b0`. `rip` was `0x555555562c26` and is now `0x555555562c2b`. The instruction is 5 bytes long (`e8 55 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 125 of 167, line 79: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Next+83>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2f     <main.main_Next+87>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x5555556e203b`. The processor calculates 0x5555556e203b + 4 = 0x5555556e203f and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e203b` and is now `0x5555556e203f`. `rip` was `0x555555562c2b` and is now `0x555555562c2f`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 167, line 80: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+87>:    lea    rax,[rip+0x17f411]        # 0x5555556e2047
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c36     <main.main_Next+94>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2047` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2047`. `rip` was `0x555555562c2f` and is now `0x555555562c36`. The instruction is 7 bytes long (`48 8d 05 11 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 167, line 81: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+94>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c39     <main.main_Next+97>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e203f`, with `rax`, which holds `0x5555556e2047`. Secretly it subtracts: 0x5555556e203f − 0x5555556e2047 = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c36` and is now `0x555555562c39`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 167, line 82: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c39 <main.main_Next+97>:    jb     0x555555562bd8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd8     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c39` and is now `0x555555562bd8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 167, line 65: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e203f
0x5555556e203f:    0x00    0x00    0x87    0x43
(gdb) stepi
(gdb) info registers
* rax 0x43870000         1132920832             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bda     <main.main_Next+2>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e203f
0x5555556e203f:    0x00    0x00    0x87    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e203f`. That is the address: `0x5555556e203f`. That is the place that we call `Angles+28`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0x43870000`. Before, `eax` held `0x556e2047`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e2047` and is now `0x43870000`. `rip` was `0x555555562bd8` and is now `0x555555562bda`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e203f` (`Angles+28`): `00 00 87 43`. The lowest byte stands first. Reading does not change them. As a number that is `0x43870000`.

#### Step 130 of 167, line 66: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bda <main.main_Next+2>:    mov    DWORD PTR [rip+0x1843f4],eax        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x34    0x43
(gdb) stepi
(gdb) info registers
  rax 0x43870000         1132920832             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be0     <main.main_Next+8>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x87    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0x43870000`. Before, the memory at `[Now]` held `0x43340000`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562bda` and is now `0x555555562be0`. The instruction is 6 bytes long (`89 05 f4 43 18 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 34 43` and are now `00 00 87 43`. The lowest byte stands first. As a number that is `0x43870000`.

#### Step 131 of 167, line 67: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e203f
0x5555556e203f:    0x00    0x00    0x87    0x43
(gdb) stepi
(gdb) info registers
  rax 0x43870000         1132920832             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be4     <main.main_Next+12>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e203f
0x5555556e203f:    0x00    0x00    0x87    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4387, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4387, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43870000, 0x0, 0x0, 0x0}, v2_double = {0x43870000, 0x0}, v16_int8 = {0x0, 0x0, 0x87, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4387, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43870000, 0x0, 0x0, 0x0}, v2_int64 = {0x43870000, 0x0}, uint128 = 0x43870000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e203f`. That is the address: `0x5555556e203f`. That is the place that we call `Angles+28`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 270. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e203f` (`Angles+28`): `00 00 87 43`. The lowest byte stands first. Reading does not change them. As a float that is 270.

#### Step 132 of 167, line 68: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main.main_Next+12>:    call   0x555555562d8a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be9     <main.main_Next+17>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x242              [ ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf80001e, 0x0, 0x0, 0x0}, v2_double = {0xbf80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf80001e, 0x0, 0x0, 0x0}, v2_int64 = {0xbf80001e, 0x0}, uint128 = 0xbf80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x401de9e7, 0x0, 0x0, 0x0}, v2_double = {0x401de9e7, 0x0}, v16_int8 = {0xe7, 0xe9, 0x1d, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x401de9e7, 0x0, 0x0, 0x0}, v2_int64 = {0x401de9e7, 0x0}, uint128 = 0x401de9e7}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: -1.000004. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x43870000` and is now `0x1`. `rip` was `0x555555562be4` and is now `0x555555562be9`. The instruction is 5 bytes long (`e8 a1 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 133 of 167, line 69: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562be9 <main.main_Next+17>:    movss  DWORD PTR [rip+0x1843e7],xmm0        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf1     <main.main_Next+25>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x1e    0x00    0x80    0xbf
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf80001e, 0x0, 0x0, 0x0}, v2_double = {0xbf80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf80001e, 0x0, 0x0, 0x0}, v2_int64 = {0xbf80001e, 0x0}, uint128 = 0xbf80001e}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is -1.000004.
- **Registers:**  `rip` was `0x555555562be9` and is now `0x555555562bf1`. The instruction is 8 bytes long (`f3 0f 11 05 e7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd8` were `00 00 00 00` and are now `1e 00 80 bf`. The lowest byte stands first. As a float that is -1.000004.

#### Step 134 of 167, line 70: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e203f
0x5555556e203f:    0x00    0x00    0x87    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf5     <main.main_Next+29>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e203f
0x5555556e203f:    0x00    0x00    0x87    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4387, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4387, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43870000, 0x0, 0x0, 0x0}, v2_double = {0x43870000, 0x0}, v16_int8 = {0x0, 0x0, 0x87, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4387, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43870000, 0x0, 0x0, 0x0}, v2_int64 = {0x43870000, 0x0}, uint128 = 0x43870000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e203f`. That is the address: `0x5555556e203f`. That is the place that we call `Angles+28`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 270. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf5`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e203f` (`Angles+28`): `00 00 87 43`. The lowest byte stands first. Reading does not change them. As a float that is 270.

#### Step 135 of 167, line 71: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x555555562bf5 <main.main_Next+29>:    call   0x555555562d80 <Cosine>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bfa     <main.main_Next+34>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562bf5` and is now `0x555555562bfa`. The instruction is 5 bytes long (`e8 86 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 136 of 167, line 72: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bfa <main.main_Next+34>:    movss  DWORD PTR [rip+0x1843da],xmm0        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x1e    0x00    0x80    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c02     <main.main_Next+42>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is 0.
- **Registers:**  `rip` was `0x555555562bfa` and is now `0x555555562c02`. The instruction is 8 bytes long (`f3 0f 11 05 da 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fdc` were `1e 00 80 bf` and are now `00 00 00 00`. The lowest byte stands first. As a float that is 0.

#### Step 137 of 167, line 73: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c02 <main.main_Next+42>:    lea    rdi,[rip+0x17f407]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c09     <main.main_Next+49>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6b0` and is now `0x5555556e2010`. `rip` was `0x555555562c02` and is now `0x555555562c09`. The instruction is 7 bytes long (`48 8d 3d 07 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 167, line 74: `cvtss2sd xmm0, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Next+49>:    cvtss2sd xmm0,DWORD PTR [rip+0x1843c3]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x87    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c11     <main.main_Next+57>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x87    0x43
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0xe000, 0x4070, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xe000, 0x4070, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x4070e000, 0x0, 0x0}, v2_double = {0x4070e00000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xe0, 0x70, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xe000, 0x4070, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x4070e000, 0x0, 0x0}, v2_int64 = {0x4070e00000000000, 0x0}, uint128 = 0x4070e00000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It makes a double (8 bytes) from the float 270. The result is 270. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562c11`. The instruction is 8 bytes long (`f3 0f 5a 05 c3 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 87 43`. The lowest byte stands first. Reading does not change them. As a float that is 270.

#### Step 139 of 167, line 75: `cvtss2sd xmm1, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c11 <main.main_Next+57>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843bf]        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x1e    0x00    0x80    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c19     <main.main_Next+65>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x1e    0x00    0x80    0xbf
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc000, 0x3, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0x3, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0xbff00003, 0x0, 0x0}, v2_double = {0xbff00003c0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0x3, 0x0, 0xf0, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc000, 0x3, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0xbff00003, 0x0, 0x0}, v2_int64 = {0xbff00003c0000000, 0x0}, uint128 = 0xbff00003c0000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It makes a double (8 bytes) from the float -1.000004. The result is -1.000003576. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c11` and is now `0x555555562c19`. The instruction is 8 bytes long (`f3 0f 5a 0d bf 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd8`: `1e 00 80 bf`. The lowest byte stands first. Reading does not change them. As a float that is -1.000004.

#### Step 140 of 167, line 76: `cvtss2sd xmm2, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c19 <main.main_Next+65>:    cvtss2sd xmm2,DWORD PTR [rip+0x1843bb]        # 0x5555556e6fdc
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c21     <main.main_Next+73>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fdc
0x5555556e6fdc:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fdc`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c19` and is now `0x555555562c21`. The instruction is 8 bytes long (`f3 0f 5a 15 bb 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fdc`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 141 of 167, line 77: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Next+73>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c26     <main.main_Next+78>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `1`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x3`. `rip` was `0x555555562c21` and is now `0x555555562c26`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 167, line 78: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+78>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203f     93824993861695         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2b     <main.main_Next+83>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_double = {0xffffffffffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffff0000, 0xffff0000}, v2_int64 = {0xffffffffffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffffffffffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x18`. `rdi` was `0x5555556e2010` and is now `0x7fffffffe6b0`. `rip` was `0x555555562c26` and is now `0x555555562c2b`. The instruction is 5 bytes long (`e8 55 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 143 of 167, line 79: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Next+83>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e2043     93824993861699         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2f     <main.main_Next+87>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x5555556e203f`. The processor calculates 0x5555556e203f + 4 = 0x5555556e2043 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e203f` and is now `0x5555556e2043`. `rip` was `0x555555562c2b` and is now `0x555555562c2f`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 167, line 80: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+87>:    lea    rax,[rip+0x17f411]        # 0x5555556e2047
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2043     93824993861699         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c36     <main.main_Next+94>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2047` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2047`. `rip` was `0x555555562c2f` and is now `0x555555562c36`. The instruction is 7 bytes long (`48 8d 05 11 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 145 of 167, line 81: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+94>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2043     93824993861699         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c39     <main.main_Next+97>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2043`, with `rax`, which holds `0x5555556e2047`. Secretly it subtracts: 0x5555556e2043 − 0x5555556e2047 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c36` and is now `0x555555562c39`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 167, line 82: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c39 <main.main_Next+97>:    jb     0x555555562bd8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2047     93824993861703         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2043     93824993861699         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd8     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c39` and is now `0x555555562bd8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 10 to 146 of the 167 steps of `table`.** You find all of them in the extra book [51-angles.pdf](../textbook/steps/51-angles.pdf).

---

## More Programs

The extra book [51-angles.pdf](../textbook/steps/51-angles.pdf) shows the steps of the other programs of this chapter, too: `broken` (52), `fixed` (50), `hand` (65), `radar` (89), `spiral` (72), `walker` (122).

[Back to Week 73](WEEK073.md)
