# Week 91a: Every Line and Every Step in GDB

This is the second notebook of [Week 91](WEEK091.md), *Things: Eight Sides, Solid Bodies and New Things*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 90a](../WEEK090/WEEK090a.md) has stopped. There you also find the source code of `things`, and the way into `gdb`.

#### Step 72 of 844, line 134: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x555555562cc2 <main.main_Doors+20>:    call   0x55555556443b <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
* rcx 0x7                7                      r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555beb650     93824999142992         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x55555803e9d0     93825037232592         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cc7     <main.main_Doors+25>   gs_base 0x0                0
* r8  0x7fffebddc1c8     140737150566856        eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x27, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, uint128 = 0xc4278ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_double = {0x0, 0xc10888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x8, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_int64 = {0x0, 0xc10888a93fccccfd}, uint128 = 0xc10888a93fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x29, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, uint128 = 0xc4298ad2000000003eaf1d6c3f708fee}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x5`. `rcx` was `0x7ffff5fde2c8` and is now `0x7`. `rdx` was `0x7ffff47a32cd` and is now `0x555555beb650`. `rsi` was `0xb44` and is now `0x55555803e9d0`. `r8` was `0xb44` and is now `0x7fffebddc1c8`. `rip` was `0x555555562cc2` and is now `0x555555562cc7`. The instruction is 5 bytes long (`e8 74 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 844, line 135: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562cc7 <main.main_Doors+25>:    call   0x5555555666bf <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd368     93824996070248         ss     0x2b               43
* rcx 0xff               255                    r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043300     93825037251328         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ccc     <main.main_Doors+30>   gs_base 0x0                0
* r8  0x5555580a4be0     93825037650912         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_double = {0xbf7f1408, 0x0}, v16_int8 = {0x8, 0x14, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7f1408, 0x0}, uint128 = 0xbf7f1408}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44800000, 0x0, 0x0, 0x0}, v2_double = {0x44800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44800000, 0x0, 0x0, 0x0}, v2_int64 = {0x44800000, 0x0}, uint128 = 0x44800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fb80000, 0x0, 0x0, 0x0}, v2_double = {0x3fb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3fb80000, 0x0}, uint128 = 0x3fb80000}
```

- **What:** It calls a function that we did not write: `Draw_Walls`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x555555905ea8`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x555555beb650` and is now `0x555555905ea8`. `rsi` was `0x55555803e9d0` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043300`. `r8` was `0x7fffebddc1c8` and is now `0x5555580a4be0`. `r10` was `0x5555556e565c` and is now `0x5555558fd368`. `rip` was `0x555555562cc7` and is now `0x555555562ccc`. The instruction is 5 bytes long (`e8 f3 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 74 of 844, line 136: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x555555562ccc <main.main_Doors+30>:    call   0x555555563d9c <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x5555558fd3b8     93824996070328         ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043300     93825037251328         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cd1     <main.main_Doors+35>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_double = {0xbf7e352c, 0x0}, v16_int8 = {0x2c, 0x35, 0x7e, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7e352c, 0x0}, uint128 = 0xbf7e352c}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44180000, 0x0, 0x0, 0x0}, v2_double = {0x44180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44180000, 0x0, 0x0, 0x0}, v2_int64 = {0x44180000, 0x0}, uint128 = 0x44180000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43600000, 0x0, 0x0, 0x0}, v2_double = {0x43600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43600000, 0x0, 0x0, 0x0}, v2_int64 = {0x43600000, 0x0}, uint128 = 0x43600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc1180000, 0x0, 0x0, 0x0}, v2_double = {0xc1180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0xc1, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc1180000, 0x0, 0x0, 0x0}, v2_int64 = {0xc1180000, 0x0}, uint128 = 0xc1180000}
```

- **What:** It calls a function that we did not write: `Draw_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x0` and is now `0x555558043300`. `r11` was `0x5555579562a0` and is now `0x5555558fd3b8`. `rip` was `0x555555562ccc` and is now `0x555555562cd1`. The instruction is 5 bytes long (`e8 cb 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 75 of 844, line 137: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x555555562cd1 <main.main_Doors+35>:    call   0x5555555658f8 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x3f800000         1065353216             ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043300     93825037251328         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cd6     <main.main_Doors+40>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475e2bd, 0x0, 0x0, 0x0}, v2_double = {0x4475e2bd, 0x0}, v16_int8 = {0xbd, 0xe2, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475e2bd, 0x0, 0x0, 0x0}, v2_int64 = {0x4475e2bd, 0x0}, uint128 = 0x4475e2bd}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42638b62, 0x0, 0x0, 0x0}, v2_double = {0x42638b62, 0x0}, v16_int8 = {0x62, 0x8b, 0x63, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42638b62, 0x0, 0x0, 0x0}, v2_int64 = {0x42638b62, 0x0}, uint128 = 0x42638b62}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x5555558fd3b8` and is now `0x3f800000`. `rip` was `0x555555562cd1` and is now `0x555555562cd6`. The instruction is 5 bytes long (`e8 22 2c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 76 of 844, line 138: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x555555562cd6 <main.main_Doors+40>:    call   0x555555564457 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7                7                    * r11 0x7c7f             31871                  ds     0x0                0
* rdx 0x5555559c7830     93824996898864         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x55555803e9d0     93825037232592         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cdb     <main.main_Doors+45>   gs_base 0x0                0
* r8  0x7fffebd32010     140737149870096        eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x4200, 0xffea, 0x2700, 0x8, 0x0, 0x0, 0xd900, 0xfff7}, v8_half = {0x4200, 0xffea, 0x2700, 0x8, 0x0, 0x0, 0xd900, 0xfff7}, v4_float = {0xffea4200, 0x82700, 0x0, 0xfff7d900}, v2_double = {0x82700ffea4200, 0xfff7d90000000000}, v16_int8 = {0x0, 0x42, 0xea, 0xff, 0x0, 0x27, 0x8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd9, 0xf7, 0xff}, v8_int16 = {0x4200, 0xffea, 0x2700, 0x8, 0x0, 0x0, 0xd900, 0xfff7}, v4_int32 = {0xffea4200, 0x82700, 0x0, 0xfff7d900}, v2_int64 = {0x82700ffea4200, 0xfff7d90000000000}, uint128 = 0xfff7d9000000000000082700ffea4200}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcba2, 0x73e, 0x0, 0x0, 0xbe00, 0x15, 0x0, 0x0}, v8_half = {0xcba2, 0x73e, 0x0, 0x0, 0xbe00, 0x15, 0x0, 0x0}, v4_float = {0x73ecba2, 0x0, 0x15be00, 0x0}, v2_double = {0x73ecba2, 0x15be00}, v16_int8 = {0xa2, 0xcb, 0x3e, 0x7, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbe, 0x15, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xcba2, 0x73e, 0x0, 0x0, 0xbe00, 0x15, 0x0, 0x0}, v4_int32 = {0x73ecba2, 0x0, 0x15be00, 0x0}, v2_int64 = {0x73ecba2, 0x15be00}, uint128 = 0x15be0000000000073ecba2}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xac0f, 0xf3f0, 0xffff, 0xffff, 0x4200, 0xffea, 0x2700, 0x8}, v8_half = {0xac0f, 0xf3f0, 0xffff, 0xffff, 0x4200, 0xffea, 0x2700, 0x8}, v4_float = {0xf3f0ac0f, 0xffffffff, 0xffea4200, 0x82700}, v2_double = {0xfffffffff3f0ac0f, 0x82700ffea4200}, v16_int8 = {0xf, 0xac, 0xf0, 0xf3, 0xff, 0xff, 0xff, 0xff, 0x0, 0x42, 0xea, 0xff, 0x0, 0x27, 0x8, 0x0}, v8_int16 = {0xac0f, 0xf3f0, 0xffff, 0xffff, 0x4200, 0xffea, 0x2700, 0x8}, v4_int32 = {0xf3f0ac0f, 0xffffffff, 0xffea4200, 0x82700}, v2_int64 = {0xfffffffff3f0ac0f, 0x82700ffea4200}, uint128 = 0x82700ffea4200fffffffff3f0ac0f}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x27, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, uint128 = 0xc4278ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x37bd, 0xfa7e, 0xaced, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x37bd, 0xfa7e, 0xaced, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfa7e37bd, 0xaced, 0x0, 0x0}, v2_double = {0xacedfa7e37bd, 0x0}, v16_int8 = {0xbd, 0x37, 0x7e, 0xfa, 0xed, 0xac, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x37bd, 0xfa7e, 0xaced, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfa7e37bd, 0xaced, 0x0, 0x0}, v2_int64 = {0xacedfa7e37bd, 0x0}, uint128 = 0xacedfa7e37bd}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x345e, 0xf8c1, 0x554e, 0x0, 0xcba2, 0x73e, 0x0, 0x0}, v8_half = {0x345e, 0xf8c1, 0x554e, 0x0, 0xcba2, 0x73e, 0x0, 0x0}, v4_float = {0xf8c1345e, 0x554e, 0x73ecba2, 0x0}, v2_double = {0x554ef8c1345e, 0x73ecba2}, v16_int8 = {0x5e, 0x34, 0xc1, 0xf8, 0x4e, 0x55, 0x0, 0x0, 0xa2, 0xcb, 0x3e, 0x7, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x345e, 0xf8c1, 0x554e, 0x0, 0xcba2, 0x73e, 0x0, 0x0}, v4_int32 = {0xf8c1345e, 0x554e, 0x73ecba2, 0x0}, v2_int64 = {0x554ef8c1345e, 0x73ecba2}, uint128 = 0x73ecba20000554ef8c1345e}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x37bd, 0xfa7e, 0xaced, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x37bd, 0xfa7e, 0xaced, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfa7e37bd, 0xaced, 0x0, 0x0}, v2_double = {0xacedfa7e37bd, 0x0}, v16_int8 = {0xbd, 0x37, 0x7e, 0xfa, 0xed, 0xac, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x37bd, 0xfa7e, 0xaced, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfa7e37bd, 0xaced, 0x0, 0x0}, v2_int64 = {0xacedfa7e37bd, 0x0}, uint128 = 0xacedfa7e37bd}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x555555905ea8` and is now `0x5555559c7830`. `rsi` was `0x555558043300` and is now `0x55555803e9d0`. `rdi` was `0x555558043300` and is now `0x7fffebd32010`. `r8` was `0x5555580a4be0` and is now `0x7fffebd32010`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd368` and is now `0x7fffebddc1c8`. `r11` was `0x3f800000` and is now `0x7c7f`. `rip` was `0x555555562cd6` and is now `0x555555562cdb`. The instruction is 5 bytes long (`e8 7c 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 77 of 844, line 139: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562cdb <main.main_Doors+45>:    call   0x55555556607a <Stop_View>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ce0     <main.main_Doors+50>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7` and is now `0x7ffff5fde2c8`. `rdx` was `0x5555559c7830` and is now `0x7ffff47a32cd`. `rsi` was `0x55555803e9d0` and is now `0xb44`. `r8` was `0x7fffebd32010` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x7c7f` and is now `0x5555579562a0`. `rip` was `0x555555562cdb` and is now `0x555555562ce0`. The instruction is 5 bytes long (`e8 9a 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 78 of 844, line 140: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562ce0 <main.main_Doors+50>:    call   0x555555564f44 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x198dd            104669               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ce5     <main.main_Doors+55>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1714, 0x235, 0x616b, 0x3fe4, 0x4bc8, 0x1987, 0x1bdd, 0x3fe6}, v8_half = {0x1714, 0x235, 0x616b, 0x3fe4, 0x4bc8, 0x1987, 0x1bdd, 0x3fe6}, v4_float = {0x2351714, 0x3fe4616b, 0x19874bc8, 0x3fe61bdd}, v2_double = {0x3fe4616b02351714, 0x3fe61bdd19874bc8}, v16_int8 = {0x14, 0x17, 0x35, 0x2, 0x6b, 0x61, 0xe4, 0x3f, 0xc8, 0x4b, 0x87, 0x19, 0xdd, 0x1b, 0xe6, 0x3f}, v8_int16 = {0x1714, 0x235, 0x616b, 0x3fe4, 0x4bc8, 0x1987, 0x1bdd, 0x3fe6}, v4_int32 = {0x2351714, 0x3fe4616b, 0x19874bc8, 0x3fe61bdd}, v2_int64 = {0x3fe4616b02351714, 0x3fe61bdd19874bc8}, uint128 = 0x3fe61bdd19874bc83fe4616b02351714}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x4bc8, 0x1987, 0x1bdd, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4bc8, 0x1987, 0x1bdd, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x19874bc8, 0x3fe61bdd, 0x0, 0x0}, v2_double = {0x3fe61bdd19874bc8, 0x0}, v16_int8 = {0xc8, 0x4b, 0x87, 0x19, 0xdd, 0x1b, 0xe6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x4bc8, 0x1987, 0x1bdd, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x19874bc8, 0x3fe61bdd, 0x0, 0x0}, v2_int64 = {0x3fe61bdd19874bc8, 0x0}, uint128 = 0x3fe61bdd19874bc8}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7ffff5fde2c8` and is now `0x198dd`. `rdx` was `0x7ffff47a32cd` and is now `0x1`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555559d9de0`. `r8` was `0xb44` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x5555579562a0` and is now `0x7ffff7d00740`. `rip` was `0x555555562ce0` and is now `0x555555562ce5`. The instruction is 5 bytes long (`e8 5f 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 79 of 844, line 141: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562ce5 <main.main_Doors+55>:    jmp    0x555555562c5c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x198dd            104669                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c5c     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562ce5` and is now `0x555555562c5c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 844, line 113: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c5c <main.main_Next>:    call   0x555555564f05 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5d0     140737488348624        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c61     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe630, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe630, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe630, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_double = {0x7fffffffe630, 0x7ffff4dbeb48}, v16_int8 = {0x30, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x48, 0xeb, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe630, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe630, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_int64 = {0x7fffffffe630, 0x7ffff4dbeb48}, uint128 = 0x7ffff4dbeb4800007fffffffe630}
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
xmm7           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffffff, 0xffffffffffffffff}, v16_int8 = {0xff <repeats 16 times>}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffffff, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffffff}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v8_half = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_float = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_double = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_int32 = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_int64 = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, uint128 = 0x3f7f00003f7f00003f7f00003f7f0000}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x198dd` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe5d0`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c5c` and is now `0x555555562c61`. The instruction is 5 bytes long (`e8 a4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 81 of 844, line 114: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c61 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5d0     140737488348624        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c63     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c61` and is now `0x555555562c63`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 844, line 115: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c63 <main.main_Next+7>:    je     0x555555562cea <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5d0     140737488348624        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c69     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c63` and is now `0x555555562c69`. The instruction is 6 bytes long (`0f 84 81 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 844, line 116: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x555555562c69 <main.main_Next+13>:    call   0x555555564c6b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                    * r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x109              265                    r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c6e     <main.main_Next+18>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x109`. `rdi` was `0x7fffebd4d3ac` and is now `0x109`. `r10` was `0x7fffffffe5d0` and is now `0x5555556e208c`. `r11` was `0x1` and is now `0x3`. `rip` was `0x555555562c69` and is now `0x555555562c6e`. The instruction is 5 bytes long (`e8 fd 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 84 of 844, line 117: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x555555562c6e <main.main_Next+18>:    call   0x555555564d35 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                      r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x44               68                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c73     <main.main_Next+23>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x109` and is now `0x44`. `rdi` was `0x109` and is now `0x44`. `rip` was `0x555555562c6e` and is now `0x555555562c73`. The instruction is 5 bytes long (`e8 c2 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 85 of 844, line 118: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c73 <main.main_Next+23>:    lea    rdi,[rip+0x18274a]        # 0x5555556e53c4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                      r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c7a     <main.main_Next+30>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53c4` goes into `rdi`.
- **Registers:**  `rdi` was `0x44` and is now `0x5555556e53c4`. `rip` was `0x555555562c73` and is now `0x555555562c7a`. The instruction is 7 bytes long (`48 8d 3d 4a 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 844, line 119: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x555555562c7a <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x32d332]        # 0x55555588ffb4
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                      r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c82     <main.main_Next+38>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb4`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c7a` and is now `0x555555562c82`. The instruction is 8 bytes long (`f3 0f 10 05 32 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 87 of 844, line 120: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x555555562c82 <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x32d32e]        # 0x55555588ffb8
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                      r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c8a     <main.main_Next+46>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb8`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c82` and is now `0x555555562c8a`. The instruction is 8 bytes long (`f3 0f 10 0d 2e d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 88 of 844, line 121: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x555555562c8a <main.main_Next+46>:    call   0x55555556520a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555557978990     93825030130064         ss     0x2b               43
* rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c8f     <main.main_Next+51>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x2` and is now `0x43400000`. `r10` was `0x5555556e208c` and is now `0x555557978990`. `rip` was `0x555555562c8a` and is now `0x555555562c8f`. The instruction is 5 bytes long (`e8 7b 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 89 of 844, line 122: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c8f <main.main_Next+51>:    lea    rdi,[rip+0x18272e]        # 0x5555556e53c4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978990     93825030130064         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c96     <main.main_Next+58>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53c4` goes into `rdi`.
- **Registers:**  `rip` was `0x555555562c8f` and is now `0x555555562c96`. The instruction is 7 bytes long (`48 8d 3d 2e 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 844, line 123: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x555555562c96 <main.main_Next+58>:    call   0x555555565277 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978990     93825030130064         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c9b     <main.main_Next+63>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x242              [ ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c96` and is now `0x555555562c9b`. The instruction is 5 bytes long (`e8 dc 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 844, line 124: `mov edi, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c9b <main.main_Next+63>:    mov    edi,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978990     93825030130064         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ca0     <main.main_Next+68>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It puts the number 69 (in hex `0x45`) into `edi`. That fills 4 bytes. Before, `edi` held `0x556e53c4`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x5555556e53c4` and is now `0x45`. `rip` was `0x555555562c9b` and is now `0x555555562ca0`. The instruction is 5 bytes long (`bf 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 844, line 125: `call IsKeyPressed wrt ..plt`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x555555562ca0 <main.main_Next+68>:    call   0x555555562de6 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ca5     <main.main_Next+73>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyPressed wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x555557978990` and is now `0x5555556e208c`. `rip` was `0x555555562ca0` and is now `0x555555562ca5`. The instruction is 5 bytes long (`e8 41 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 93 of 844, line 126: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562ca5 <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ca7     <main.main_Next+75>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562ca5` and is now `0x555555562ca7`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 844, line 127: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562ca7 <main.main_Next+75>:    je     0x555555562cae <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cae     <main.main_Doors>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562ca7` and is now `0x555555562cae`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 844, line 130: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x555555562cae <main.main_Doors>:    call   0x555555563387 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cb3     <main.main_Doors+5>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562cae` and is now `0x555555562cb3`. The instruction is 5 bytes long (`e8 d4 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 96 of 844, line 131: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x555555562cb3 <main.main_Doors+5>:    call   0x5555555659e8 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e565c     93824993875548         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555890758     93824995624792         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cb8     <main.main_Doors+10>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3e80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3e80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e800001, 0x0, 0x0, 0x0}, v2_double = {0x3e800001, 0x0}, v16_int8 = {0x1, 0x0, 0x80, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3e80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e800001, 0x0, 0x0, 0x0}, v2_int64 = {0x3e800001, 0x0}, uint128 = 0x3e800001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x49044000, 0x0, 0x0, 0x0}, v2_double = {0x49044000, 0x0}, v16_int8 = {0x0, 0x40, 0x4, 0x49, 0x0 <repeats 12 times>}, v8_int16 = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x49044000, 0x0, 0x0, 0x0}, v2_int64 = {0x49044000, 0x0}, uint128 = 0x49044000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4543868, 0x0, 0x0, 0x0}, v2_double = {0xc4543868, 0x0}, v16_int8 = {0x68, 0x38, 0x54, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4543868, 0x0, 0x0, 0x0}, v2_int64 = {0xc4543868, 0x0}, uint128 = 0xc4543868}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3f20000, 0x0, 0x0, 0x0}, v2_double = {0xc3f20000, 0x0}, v16_int8 = {0x0, 0x0, 0xf2, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3f20000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3f20000, 0x0}, uint128 = 0xc3f20000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4380000, 0x0, 0x0, 0x0}, v2_double = {0xc4380000, 0x0}, v16_int8 = {0x0, 0x0, 0x38, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4380000, 0x0, 0x0, 0x0}, v2_int64 = {0xc4380000, 0x0}, uint128 = 0xc4380000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x45` and is now `0x555555890758`. `r10` was `0x5555556e208c` and is now `0x5555556e565c`. `rip` was `0x555555562cb3` and is now `0x555555562cb8`. The instruction is 5 bytes long (`e8 30 2d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 97 of 844, line 132: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x555555562cb8 <main.main_Doors+10>:    call   0x555555564e2f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555890758     93824995624792         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cbd     <main.main_Doors+15>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
```

- **What:** It calls a function that we did not write: `Set_Eye`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562cb8` and is now `0x555555562cbd`. The instruction is 5 bytes long (`e8 72 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 98 of 844, line 133: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562cbd <main.main_Doors+15>:    call   0x55555556602e <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cc2     <main.main_Doors+20>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x29, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, uint128 = 0xc4298ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x27, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, uint128 = 0xc4278ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x29, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, uint128 = 0xc4298ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc14cccfd}, v2_double = {0x8000000080000000, 0xc14cccfd3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0xfd, 0xcc, 0x4c, 0xc1}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc14cccfd}, v2_int64 = {0x8000000080000000, 0xc14cccfd3fccccfd}, uint128 = 0xc14cccfd3fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x1d43, 0x3eaf, 0x8fb6, 0xbf70, 0x0, 0x0, 0x1238, 0x41e4}, v8_half = {0x1d43, 0x3eaf, 0x8fb6, 0xbf70, 0x0, 0x0, 0x1238, 0x41e4}, v4_float = {0x3eaf1d43, 0xbf708fb6, 0x0, 0x41e41238}, v2_double = {0xbf708fb63eaf1d43, 0x41e4123800000000}, v16_int8 = {0x43, 0x1d, 0xaf, 0x3e, 0xb6, 0x8f, 0x70, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x38, 0x12, 0xe4, 0x41}, v8_int16 = {0x1d43, 0x3eaf, 0x8fb6, 0xbf70, 0x0, 0x0, 0x1238, 0x41e4}, v4_int32 = {0x3eaf1d43, 0xbf708fb6, 0x0, 0x41e41238}, v2_int64 = {0xbf708fb63eaf1d43, 0x41e4123800000000}, uint128 = 0x41e4123800000000bf708fb63eaf1d43}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x43400000` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x44` and is now `0xb44`. `rdi` was `0x555555890758` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x3` and is now `0x5555579562a0`. `rip` was `0x555555562cbd` and is now `0x555555562cc2`. The instruction is 5 bytes long (`e8 6c 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 99 of 844, line 134: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x555555562cc2 <main.main_Doors+20>:    call   0x55555556443b <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
* rcx 0x7                7                      r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555beb650     93824999142992         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x55555803e9d0     93825037232592         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cc7     <main.main_Doors+25>   gs_base 0x0                0
* r8  0x7fffebddc1c8     140737150566856        eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x27, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, uint128 = 0xc4278ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc14cccfd}, v2_double = {0x0, 0xc14cccfd3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xfd, 0xcc, 0x4c, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc14cccfd}, v2_int64 = {0x0, 0xc14cccfd3fccccfd}, uint128 = 0xc14cccfd3fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x29, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, uint128 = 0xc4298ad2000000003eaf1d6c3f708fee}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x5`. `rcx` was `0x7ffff5fde2c8` and is now `0x7`. `rdx` was `0x7ffff47a32cd` and is now `0x555555beb650`. `rsi` was `0xb44` and is now `0x55555803e9d0`. `r8` was `0xb44` and is now `0x7fffebddc1c8`. `rip` was `0x555555562cc2` and is now `0x555555562cc7`. The instruction is 5 bytes long (`e8 74 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 100 of 844, line 135: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562cc7 <main.main_Doors+25>:    call   0x5555555666bf <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd368     93824996070248         ss     0x2b               43
* rcx 0xff               255                    r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043300     93825037251328         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ccc     <main.main_Doors+30>   gs_base 0x0                0
* r8  0x5555580a4be0     93825037650912         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_double = {0xbf7f1408, 0x0}, v16_int8 = {0x8, 0x14, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7f1408, 0x0}, uint128 = 0xbf7f1408}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44800000, 0x0, 0x0, 0x0}, v2_double = {0x44800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44800000, 0x0, 0x0, 0x0}, v2_int64 = {0x44800000, 0x0}, uint128 = 0x44800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fb80000, 0x0, 0x0, 0x0}, v2_double = {0x3fb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3fb80000, 0x0}, uint128 = 0x3fb80000}
```

- **What:** It calls a function that we did not write: `Draw_Walls`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x555555905ea8`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x555555beb650` and is now `0x555555905ea8`. `rsi` was `0x55555803e9d0` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043300`. `r8` was `0x7fffebddc1c8` and is now `0x5555580a4be0`. `r10` was `0x5555556e565c` and is now `0x5555558fd368`. `rip` was `0x555555562cc7` and is now `0x555555562ccc`. The instruction is 5 bytes long (`e8 f3 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 101 of 844, line 136: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x555555562ccc <main.main_Doors+30>:    call   0x555555563d9c <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x5555558fd3b8     93824996070328         ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043300     93825037251328         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cd1     <main.main_Doors+35>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_double = {0xbf7e352c, 0x0}, v16_int8 = {0x2c, 0x35, 0x7e, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7e352c, 0x0}, uint128 = 0xbf7e352c}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44180000, 0x0, 0x0, 0x0}, v2_double = {0x44180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44180000, 0x0, 0x0, 0x0}, v2_int64 = {0x44180000, 0x0}, uint128 = 0x44180000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43600000, 0x0, 0x0, 0x0}, v2_double = {0x43600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43600000, 0x0, 0x0, 0x0}, v2_int64 = {0x43600000, 0x0}, uint128 = 0x43600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc1180000, 0x0, 0x0, 0x0}, v2_double = {0xc1180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0xc1, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc1180000, 0x0, 0x0, 0x0}, v2_int64 = {0xc1180000, 0x0}, uint128 = 0xc1180000}
```

- **What:** It calls a function that we did not write: `Draw_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x0` and is now `0x555558043300`. `r11` was `0x5555579562a0` and is now `0x5555558fd3b8`. `rip` was `0x555555562ccc` and is now `0x555555562cd1`. The instruction is 5 bytes long (`e8 cb 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 102 of 844, line 137: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x555555562cd1 <main.main_Doors+35>:    call   0x5555555658f8 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x3f800000         1065353216             ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043300     93825037251328         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cd6     <main.main_Doors+40>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475e2bd, 0x0, 0x0, 0x0}, v2_double = {0x4475e2bd, 0x0}, v16_int8 = {0xbd, 0xe2, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475e2bd, 0x0, 0x0, 0x0}, v2_int64 = {0x4475e2bd, 0x0}, uint128 = 0x4475e2bd}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42638b62, 0x0, 0x0, 0x0}, v2_double = {0x42638b62, 0x0}, v16_int8 = {0x62, 0x8b, 0x63, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42638b62, 0x0, 0x0, 0x0}, v2_int64 = {0x42638b62, 0x0}, uint128 = 0x42638b62}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x5555558fd3b8` and is now `0x3f800000`. `rip` was `0x555555562cd1` and is now `0x555555562cd6`. The instruction is 5 bytes long (`e8 22 2c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 103 of 844, line 138: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x555555562cd6 <main.main_Doors+40>:    call   0x555555564457 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7                7                    * r11 0x7c7f             31871                  ds     0x0                0
* rdx 0x5555559c7830     93824996898864         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x55555803e9d0     93825037232592         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cdb     <main.main_Doors+45>   gs_base 0x0                0
* r8  0x7fffebd32010     140737149870096        eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x4300, 0xffea, 0x2700, 0x8, 0x0, 0x0, 0xd900, 0xfff7}, v8_half = {0x4300, 0xffea, 0x2700, 0x8, 0x0, 0x0, 0xd900, 0xfff7}, v4_float = {0xffea4300, 0x82700, 0x0, 0xfff7d900}, v2_double = {0x82700ffea4300, 0xfff7d90000000000}, v16_int8 = {0x0, 0x43, 0xea, 0xff, 0x0, 0x27, 0x8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd9, 0xf7, 0xff}, v8_int16 = {0x4300, 0xffea, 0x2700, 0x8, 0x0, 0x0, 0xd900, 0xfff7}, v4_int32 = {0xffea4300, 0x82700, 0x0, 0xfff7d900}, v2_int64 = {0x82700ffea4300, 0xfff7d90000000000}, uint128 = 0xfff7d9000000000000082700ffea4300}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x7653, 0x73e, 0x0, 0x0, 0xbd00, 0x15, 0x0, 0x0}, v8_half = {0x7653, 0x73e, 0x0, 0x0, 0xbd00, 0x15, 0x0, 0x0}, v4_float = {0x73e7653, 0x0, 0x15bd00, 0x0}, v2_double = {0x73e7653, 0x15bd00}, v16_int8 = {0x53, 0x76, 0x3e, 0x7, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbd, 0x15, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x7653, 0x73e, 0x0, 0x0, 0xbd00, 0x15, 0x0, 0x0}, v4_int32 = {0x73e7653, 0x0, 0x15bd00, 0x0}, v2_int64 = {0x73e7653, 0x15bd00}, uint128 = 0x15bd0000000000073e7653}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x2224, 0xf3e7, 0xffff, 0xffff, 0x4300, 0xffea, 0x2700, 0x8}, v8_half = {0x2224, 0xf3e7, 0xffff, 0xffff, 0x4300, 0xffea, 0x2700, 0x8}, v4_float = {0xf3e72224, 0xffffffff, 0xffea4300, 0x82700}, v2_double = {0xfffffffff3e72224, 0x82700ffea4300}, v16_int8 = {0x24, 0x22, 0xe7, 0xf3, 0xff, 0xff, 0xff, 0xff, 0x0, 0x43, 0xea, 0xff, 0x0, 0x27, 0x8, 0x0}, v8_int16 = {0x2224, 0xf3e7, 0xffff, 0xffff, 0x4300, 0xffea, 0x2700, 0x8}, v4_int32 = {0xf3e72224, 0xffffffff, 0xffea4300, 0x82700}, v2_int64 = {0xfffffffff3e72224, 0x82700ffea4300}, uint128 = 0x82700ffea4300fffffffff3e72224}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x27, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, uint128 = 0xc4278ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x60aa, 0xfa74, 0xae22, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x60aa, 0xfa74, 0xae22, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfa7460aa, 0xae22, 0x0, 0x0}, v2_double = {0xae22fa7460aa, 0x0}, v16_int8 = {0xaa, 0x60, 0x74, 0xfa, 0x22, 0xae, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x60aa, 0xfa74, 0xae22, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfa7460aa, 0xae22, 0x0, 0x0}, v2_int64 = {0xae22fa7460aa, 0x0}, uint128 = 0xae22fa7460aa}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x89ad, 0xf8c1, 0x554e, 0x0, 0x7653, 0x73e, 0x0, 0x0}, v8_half = {0x89ad, 0xf8c1, 0x554e, 0x0, 0x7653, 0x73e, 0x0, 0x0}, v4_float = {0xf8c189ad, 0x554e, 0x73e7653, 0x0}, v2_double = {0x554ef8c189ad, 0x73e7653}, v16_int8 = {0xad, 0x89, 0xc1, 0xf8, 0x4e, 0x55, 0x0, 0x0, 0x53, 0x76, 0x3e, 0x7, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x89ad, 0xf8c1, 0x554e, 0x0, 0x7653, 0x73e, 0x0, 0x0}, v4_int32 = {0xf8c189ad, 0x554e, 0x73e7653, 0x0}, v2_int64 = {0x554ef8c189ad, 0x73e7653}, uint128 = 0x73e76530000554ef8c189ad}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x4300, 0xffea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4300, 0xffea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffea4300, 0x0, 0x0, 0x0}, v2_double = {0xffea4300, 0x0}, v16_int8 = {0x0, 0x43, 0xea, 0xff, 0x0 <repeats 12 times>}, v8_int16 = {0x4300, 0xffea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffea4300, 0x0, 0x0, 0x0}, v2_int64 = {0xffea4300, 0x0}, uint128 = 0xffea4300}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x60aa, 0xfa74, 0xae22, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x60aa, 0xfa74, 0xae22, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfa7460aa, 0xae22, 0x0, 0x0}, v2_double = {0xae22fa7460aa, 0x0}, v16_int8 = {0xaa, 0x60, 0x74, 0xfa, 0x22, 0xae, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x60aa, 0xfa74, 0xae22, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfa7460aa, 0xae22, 0x0, 0x0}, v2_int64 = {0xae22fa7460aa, 0x0}, uint128 = 0xae22fa7460aa}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x555555905ea8` and is now `0x5555559c7830`. `rsi` was `0x555558043300` and is now `0x55555803e9d0`. `rdi` was `0x555558043300` and is now `0x7fffebd32010`. `r8` was `0x5555580a4be0` and is now `0x7fffebd32010`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd368` and is now `0x7fffebddc1c8`. `r11` was `0x3f800000` and is now `0x7c7f`. `rip` was `0x555555562cd6` and is now `0x555555562cdb`. The instruction is 5 bytes long (`e8 7c 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 104 of 844, line 139: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562cdb <main.main_Doors+45>:    call   0x55555556607a <Stop_View>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ce0     <main.main_Doors+50>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7` and is now `0x7ffff5fde2c8`. `rdx` was `0x5555559c7830` and is now `0x7ffff47a32cd`. `rsi` was `0x55555803e9d0` and is now `0xb44`. `r8` was `0x7fffebd32010` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x7c7f` and is now `0x5555579562a0`. `rip` was `0x555555562cdb` and is now `0x555555562ce0`. The instruction is 5 bytes long (`e8 9a 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 105 of 844, line 140: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562ce0 <main.main_Doors+50>:    call   0x555555564f44 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x198dd            104669               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ce5     <main.main_Doors+55>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x8f54, 0x8c79, 0x20e, 0x3fe9, 0xa78c, 0xda7c, 0xbb71, 0x3fea}, v8_half = {0x8f54, 0x8c79, 0x20e, 0x3fe9, 0xa78c, 0xda7c, 0xbb71, 0x3fea}, v4_float = {0x8c798f54, 0x3fe9020e, 0xda7ca78c, 0x3feabb71}, v2_double = {0x3fe9020e8c798f54, 0x3feabb71da7ca78c}, v16_int8 = {0x54, 0x8f, 0x79, 0x8c, 0xe, 0x2, 0xe9, 0x3f, 0x8c, 0xa7, 0x7c, 0xda, 0x71, 0xbb, 0xea, 0x3f}, v8_int16 = {0x8f54, 0x8c79, 0x20e, 0x3fe9, 0xa78c, 0xda7c, 0xbb71, 0x3fea}, v4_int32 = {0x8c798f54, 0x3fe9020e, 0xda7ca78c, 0x3feabb71}, v2_int64 = {0x3fe9020e8c798f54, 0x3feabb71da7ca78c}, uint128 = 0x3feabb71da7ca78c3fe9020e8c798f54}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xa78c, 0xda7c, 0xbb71, 0x3fea, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa78c, 0xda7c, 0xbb71, 0x3fea, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xda7ca78c, 0x3feabb71, 0x0, 0x0}, v2_double = {0x3feabb71da7ca78c, 0x0}, v16_int8 = {0x8c, 0xa7, 0x7c, 0xda, 0x71, 0xbb, 0xea, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xa78c, 0xda7c, 0xbb71, 0x3fea, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xda7ca78c, 0x3feabb71, 0x0, 0x0}, v2_int64 = {0x3feabb71da7ca78c, 0x0}, uint128 = 0x3feabb71da7ca78c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7ffff5fde2c8` and is now `0x198dd`. `rdx` was `0x7ffff47a32cd` and is now `0x1`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555559d9de0`. `r8` was `0xb44` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x5555579562a0` and is now `0x7ffff7d00740`. `rip` was `0x555555562ce0` and is now `0x555555562ce5`. The instruction is 5 bytes long (`e8 5f 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 106 of 844, line 141: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562ce5 <main.main_Doors+55>:    jmp    0x555555562c5c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x198dd            104669                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c5c     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562ce5` and is now `0x555555562c5c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 844, line 113: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c5c <main.main_Next>:    call   0x555555564f05 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5d0     140737488348624        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c61     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe630, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe630, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe630, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_double = {0x7fffffffe630, 0x7ffff4dbeb48}, v16_int8 = {0x30, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x48, 0xeb, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe630, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe630, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_int64 = {0x7fffffffe630, 0x7ffff4dbeb48}, uint128 = 0x7ffff4dbeb4800007fffffffe630}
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
xmm7           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffffff, 0xffffffffffffffff}, v16_int8 = {0xff <repeats 16 times>}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffffff, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffffff}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v8_half = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_float = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_double = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_int32 = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_int64 = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, uint128 = 0x3f7f00003f7f00003f7f00003f7f0000}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x198dd` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe5d0`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c5c` and is now `0x555555562c61`. The instruction is 5 bytes long (`e8 a4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 108 of 844, line 114: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c61 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5d0     140737488348624        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c63     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c61` and is now `0x555555562c63`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 844, line 115: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c63 <main.main_Next+7>:    je     0x555555562cea <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5d0     140737488348624        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c69     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c63` and is now `0x555555562c69`. The instruction is 6 bytes long (`0f 84 81 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 844, line 116: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x555555562c69 <main.main_Next+13>:    call   0x555555564c6b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                    * r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x109              265                    r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c6e     <main.main_Next+18>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x109`. `rdi` was `0x7fffebd4d3ac` and is now `0x109`. `r10` was `0x7fffffffe5d0` and is now `0x5555556e208c`. `r11` was `0x1` and is now `0x4`. `rip` was `0x555555562c69` and is now `0x555555562c6e`. The instruction is 5 bytes long (`e8 fd 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 111 of 844, line 117: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x555555562c6e <main.main_Next+18>:    call   0x555555564d35 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                      r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x44               68                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c73     <main.main_Next+23>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x109` and is now `0x44`. `rdi` was `0x109` and is now `0x44`. `rip` was `0x555555562c6e` and is now `0x555555562c73`. The instruction is 5 bytes long (`e8 c2 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 112 of 844, line 118: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c73 <main.main_Next+23>:    lea    rdi,[rip+0x18274a]        # 0x5555556e53c4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                      r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c7a     <main.main_Next+30>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53c4` goes into `rdi`.
- **Registers:**  `rdi` was `0x44` and is now `0x5555556e53c4`. `rip` was `0x555555562c73` and is now `0x555555562c7a`. The instruction is 7 bytes long (`48 8d 3d 4a 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 844, line 119: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x555555562c7a <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x32d332]        # 0x55555588ffb4
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                      r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c82     <main.main_Next+38>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb4`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c7a` and is now `0x555555562c82`. The instruction is 8 bytes long (`f3 0f 10 05 32 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 114 of 844, line 120: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x555555562c82 <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x32d32e]        # 0x55555588ffb8
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                      r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c8a     <main.main_Next+46>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb8`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c82` and is now `0x555555562c8a`. The instruction is 8 bytes long (`f3 0f 10 0d 2e d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 115 of 844, line 121: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x555555562c8a <main.main_Next+46>:    call   0x55555556520a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555557978990     93825030130064         ss     0x2b               43
* rcx 0x43400000         1128267776             r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c8f     <main.main_Next+51>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x2` and is now `0x43400000`. `r10` was `0x5555556e208c` and is now `0x555557978990`. `rip` was `0x555555562c8a` and is now `0x555555562c8f`. The instruction is 5 bytes long (`e8 7b 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 116 of 844, line 122: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c8f <main.main_Next+51>:    lea    rdi,[rip+0x18272e]        # 0x5555556e53c4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978990     93825030130064         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c96     <main.main_Next+58>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53c4` goes into `rdi`.
- **Registers:**  `rip` was `0x555555562c8f` and is now `0x555555562c96`. The instruction is 7 bytes long (`48 8d 3d 2e 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 844, line 123: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x555555562c96 <main.main_Next+58>:    call   0x555555565277 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978990     93825030130064         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c9b     <main.main_Next+63>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x242              [ ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c96` and is now `0x555555562c9b`. The instruction is 5 bytes long (`e8 dc 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 118 of 844, line 124: `mov edi, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c9b <main.main_Next+63>:    mov    edi,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978990     93825030130064         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ca0     <main.main_Next+68>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It puts the number 69 (in hex `0x45`) into `edi`. That fills 4 bytes. Before, `edi` held `0x556e53c4`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x5555556e53c4` and is now `0x45`. `rip` was `0x555555562c9b` and is now `0x555555562ca0`. The instruction is 5 bytes long (`bf 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 844, line 125: `call IsKeyPressed wrt ..plt`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x555555562ca0 <main.main_Next+68>:    call   0x555555562de6 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ca5     <main.main_Next+73>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyPressed wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x555557978990` and is now `0x5555556e208c`. `rip` was `0x555555562ca0` and is now `0x555555562ca5`. The instruction is 5 bytes long (`e8 41 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 120 of 844, line 126: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562ca5 <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ca7     <main.main_Next+75>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562ca5` and is now `0x555555562ca7`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 844, line 127: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562ca7 <main.main_Next+75>:    je     0x555555562cae <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cae     <main.main_Doors>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562ca7` and is now `0x555555562cae`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 844, line 130: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x555555562cae <main.main_Doors>:    call   0x555555563387 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cb3     <main.main_Doors+5>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562cae` and is now `0x555555562cb3`. The instruction is 5 bytes long (`e8 d4 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 123 of 844, line 131: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x555555562cb3 <main.main_Doors+5>:    call   0x5555555659e8 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e565c     93824993875548         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555890758     93824995624792         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cb8     <main.main_Doors+10>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3eaa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3eaa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eaaaaab, 0x0, 0x0, 0x0}, v2_double = {0x3eaaaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xaa, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3eaa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eaaaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3eaaaaab, 0x0}, uint128 = 0x3eaaaaab}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x49044000, 0x0, 0x0, 0x0}, v2_double = {0x49044000, 0x0}, v16_int8 = {0x0, 0x40, 0x4, 0x49, 0x0 <repeats 12 times>}, v8_int16 = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x49044000, 0x0, 0x0, 0x0}, v2_int64 = {0x49044000, 0x0}, uint128 = 0x49044000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4543868, 0x0, 0x0, 0x0}, v2_double = {0xc4543868, 0x0}, v16_int8 = {0x68, 0x38, 0x54, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4543868, 0x0, 0x0, 0x0}, v2_int64 = {0xc4543868, 0x0}, uint128 = 0xc4543868}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3f20000, 0x0, 0x0, 0x0}, v2_double = {0xc3f20000, 0x0}, v16_int8 = {0x0, 0x0, 0xf2, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3f20000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3f20000, 0x0}, uint128 = 0xc3f20000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4380000, 0x0, 0x0, 0x0}, v2_double = {0xc4380000, 0x0}, v16_int8 = {0x0, 0x0, 0x38, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4380000, 0x0, 0x0, 0x0}, v2_int64 = {0xc4380000, 0x0}, uint128 = 0xc4380000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x45` and is now `0x555555890758`. `r10` was `0x5555556e208c` and is now `0x5555556e565c`. `rip` was `0x555555562cb3` and is now `0x555555562cb8`. The instruction is 5 bytes long (`e8 30 2d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 124 of 844, line 132: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x555555562cb8 <main.main_Doors+10>:    call   0x555555564e2f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555890758     93824995624792         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cbd     <main.main_Doors+15>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
```

- **What:** It calls a function that we did not write: `Set_Eye`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562cb8` and is now `0x555555562cbd`. The instruction is 5 bytes long (`e8 72 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 125 of 844, line 133: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562cbd <main.main_Doors+15>:    call   0x55555556602e <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cc2     <main.main_Doors+20>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x29, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, uint128 = 0xc4298ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x27, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, uint128 = 0xc4278ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x29, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, uint128 = 0xc4298ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc188}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc188}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc18888a9}, v2_double = {0x8000000080000000, 0xc18888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x88, 0xc1}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc188}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc18888a9}, v2_int64 = {0x8000000080000000, 0xc18888a93fccccfd}, uint128 = 0xc18888a93fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x1d43, 0x3eaf, 0x8fb6, 0xbf70, 0x0, 0x0, 0x1238, 0x41e4}, v8_half = {0x1d43, 0x3eaf, 0x8fb6, 0xbf70, 0x0, 0x0, 0x1238, 0x41e4}, v4_float = {0x3eaf1d43, 0xbf708fb6, 0x0, 0x41e41238}, v2_double = {0xbf708fb63eaf1d43, 0x41e4123800000000}, v16_int8 = {0x43, 0x1d, 0xaf, 0x3e, 0xb6, 0x8f, 0x70, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x38, 0x12, 0xe4, 0x41}, v8_int16 = {0x1d43, 0x3eaf, 0x8fb6, 0xbf70, 0x0, 0x0, 0x1238, 0x41e4}, v4_int32 = {0x3eaf1d43, 0xbf708fb6, 0x0, 0x41e41238}, v2_int64 = {0xbf708fb63eaf1d43, 0x41e4123800000000}, uint128 = 0x41e4123800000000bf708fb63eaf1d43}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x43400000` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x44` and is now `0xb44`. `rdi` was `0x555555890758` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x4` and is now `0x5555579562a0`. `rip` was `0x555555562cbd` and is now `0x555555562cc2`. The instruction is 5 bytes long (`e8 6c 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 126 of 844, line 134: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x555555562cc2 <main.main_Doors+20>:    call   0x55555556443b <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
* rcx 0x7                7                      r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555beb650     93824999142992         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x55555803e9d0     93825037232592         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cc7     <main.main_Doors+25>   gs_base 0x0                0
* r8  0x7fffebddc1c8     140737150566856        eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x27, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, uint128 = 0xc4278ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc188}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc188}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc18888a9}, v2_double = {0x0, 0xc18888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x88, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc188}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc18888a9}, v2_int64 = {0x0, 0xc18888a93fccccfd}, uint128 = 0xc18888a93fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x29, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, uint128 = 0xc4298ad2000000003eaf1d6c3f708fee}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x5`. `rcx` was `0x7ffff5fde2c8` and is now `0x7`. `rdx` was `0x7ffff47a32cd` and is now `0x555555beb650`. `rsi` was `0xb44` and is now `0x55555803e9d0`. `r8` was `0xb44` and is now `0x7fffebddc1c8`. `rip` was `0x555555562cc2` and is now `0x555555562cc7`. The instruction is 5 bytes long (`e8 74 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 127 of 844, line 135: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562cc7 <main.main_Doors+25>:    call   0x5555555666bf <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd368     93824996070248         ss     0x2b               43
* rcx 0xff               255                    r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043300     93825037251328         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ccc     <main.main_Doors+30>   gs_base 0x0                0
* r8  0x5555580a4be0     93825037650912         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_double = {0xbf7f1408, 0x0}, v16_int8 = {0x8, 0x14, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7f1408, 0x0}, uint128 = 0xbf7f1408}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44800000, 0x0, 0x0, 0x0}, v2_double = {0x44800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44800000, 0x0, 0x0, 0x0}, v2_int64 = {0x44800000, 0x0}, uint128 = 0x44800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fb80000, 0x0, 0x0, 0x0}, v2_double = {0x3fb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3fb80000, 0x0}, uint128 = 0x3fb80000}
```

- **What:** It calls a function that we did not write: `Draw_Walls`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x555555905ea8`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x555555beb650` and is now `0x555555905ea8`. `rsi` was `0x55555803e9d0` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043300`. `r8` was `0x7fffebddc1c8` and is now `0x5555580a4be0`. `r10` was `0x5555556e565c` and is now `0x5555558fd368`. `rip` was `0x555555562cc7` and is now `0x555555562ccc`. The instruction is 5 bytes long (`e8 f3 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 128 of 844, line 136: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x555555562ccc <main.main_Doors+30>:    call   0x555555563d9c <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x5555558fd3b8     93824996070328         ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043300     93825037251328         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cd1     <main.main_Doors+35>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_double = {0xbf7e352c, 0x0}, v16_int8 = {0x2c, 0x35, 0x7e, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7e352c, 0x0}, uint128 = 0xbf7e352c}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44180000, 0x0, 0x0, 0x0}, v2_double = {0x44180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44180000, 0x0, 0x0, 0x0}, v2_int64 = {0x44180000, 0x0}, uint128 = 0x44180000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43600000, 0x0, 0x0, 0x0}, v2_double = {0x43600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43600000, 0x0, 0x0, 0x0}, v2_int64 = {0x43600000, 0x0}, uint128 = 0x43600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc1180000, 0x0, 0x0, 0x0}, v2_double = {0xc1180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0xc1, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc1180000, 0x0, 0x0, 0x0}, v2_int64 = {0xc1180000, 0x0}, uint128 = 0xc1180000}
```

- **What:** It calls a function that we did not write: `Draw_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x0` and is now `0x555558043300`. `r11` was `0x5555579562a0` and is now `0x5555558fd3b8`. `rip` was `0x555555562ccc` and is now `0x555555562cd1`. The instruction is 5 bytes long (`e8 cb 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 129 of 844, line 137: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x555555562cd1 <main.main_Doors+35>:    call   0x5555555658f8 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x3f800000         1065353216             ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043300     93825037251328         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cd6     <main.main_Doors+40>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475e2bd, 0x0, 0x0, 0x0}, v2_double = {0x4475e2bd, 0x0}, v16_int8 = {0xbd, 0xe2, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475e2bd, 0x0, 0x0, 0x0}, v2_int64 = {0x4475e2bd, 0x0}, uint128 = 0x4475e2bd}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42638b62, 0x0, 0x0, 0x0}, v2_double = {0x42638b62, 0x0}, v16_int8 = {0x62, 0x8b, 0x63, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42638b62, 0x0, 0x0, 0x0}, v2_int64 = {0x42638b62, 0x0}, uint128 = 0x42638b62}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x5555558fd3b8` and is now `0x3f800000`. `rip` was `0x555555562cd1` and is now `0x555555562cd6`. The instruction is 5 bytes long (`e8 22 2c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 130 of 844, line 138: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x555555562cd6 <main.main_Doors+40>:    call   0x555555564457 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7                7                    * r11 0x7c7f             31871                  ds     0x0                0
* rdx 0x5555559c7830     93824996898864         r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x55555803e9d0     93825037232592         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cdb     <main.main_Doors+45>   gs_base 0x0                0
* r8  0x7fffebd32010     140737149870096        eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x4300, 0xffea, 0x2700, 0x8, 0x0, 0x0, 0xd900, 0xfff7}, v8_half = {0x4300, 0xffea, 0x2700, 0x8, 0x0, 0x0, 0xd900, 0xfff7}, v4_float = {0xffea4300, 0x82700, 0x0, 0xfff7d900}, v2_double = {0x82700ffea4300, 0xfff7d90000000000}, v16_int8 = {0x0, 0x43, 0xea, 0xff, 0x0, 0x27, 0x8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd9, 0xf7, 0xff}, v8_int16 = {0x4300, 0xffea, 0x2700, 0x8, 0x0, 0x0, 0xd900, 0xfff7}, v4_int32 = {0xffea4300, 0x82700, 0x0, 0xfff7d900}, v2_int64 = {0x82700ffea4300, 0xfff7d90000000000}, uint128 = 0xfff7d9000000000000082700ffea4300}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x7653, 0x73e, 0x0, 0x0, 0xbd00, 0x15, 0x0, 0x0}, v8_half = {0x7653, 0x73e, 0x0, 0x0, 0xbd00, 0x15, 0x0, 0x0}, v4_float = {0x73e7653, 0x0, 0x15bd00, 0x0}, v2_double = {0x73e7653, 0x15bd00}, v16_int8 = {0x53, 0x76, 0x3e, 0x7, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbd, 0x15, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x7653, 0x73e, 0x0, 0x0, 0xbd00, 0x15, 0x0, 0x0}, v4_int32 = {0x73e7653, 0x0, 0x15bd00, 0x0}, v2_int64 = {0x73e7653, 0x15bd00}, uint128 = 0x15bd0000000000073e7653}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x4b11, 0xf3dd, 0xffff, 0xffff, 0x4300, 0xffea, 0x2700, 0x8}, v8_half = {0x4b11, 0xf3dd, 0xffff, 0xffff, 0x4300, 0xffea, 0x2700, 0x8}, v4_float = {0xf3dd4b11, 0xffffffff, 0xffea4300, 0x82700}, v2_double = {0xfffffffff3dd4b11, 0x82700ffea4300}, v16_int8 = {0x11, 0x4b, 0xdd, 0xf3, 0xff, 0xff, 0xff, 0xff, 0x0, 0x43, 0xea, 0xff, 0x0, 0x27, 0x8, 0x0}, v8_int16 = {0x4b11, 0xf3dd, 0xffff, 0xffff, 0x4300, 0xffea, 0x2700, 0x8}, v4_int32 = {0xf3dd4b11, 0xffffffff, 0xffea4300, 0x82700}, v2_int64 = {0xfffffffff3dd4b11, 0x82700ffea4300}, uint128 = 0x82700ffea4300fffffffff3dd4b11}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x27, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, uint128 = 0xc4278ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x8997, 0xfa6a, 0xaf57, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8997, 0xfa6a, 0xaf57, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfa6a8997, 0xaf57, 0x0, 0x0}, v2_double = {0xaf57fa6a8997, 0x0}, v16_int8 = {0x97, 0x89, 0x6a, 0xfa, 0x57, 0xaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8997, 0xfa6a, 0xaf57, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfa6a8997, 0xaf57, 0x0, 0x0}, v2_int64 = {0xaf57fa6a8997, 0x0}, uint128 = 0xaf57fa6a8997}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x89ad, 0xf8c1, 0x554e, 0x0, 0x7653, 0x73e, 0x0, 0x0}, v8_half = {0x89ad, 0xf8c1, 0x554e, 0x0, 0x7653, 0x73e, 0x0, 0x0}, v4_float = {0xf8c189ad, 0x554e, 0x73e7653, 0x0}, v2_double = {0x554ef8c189ad, 0x73e7653}, v16_int8 = {0xad, 0x89, 0xc1, 0xf8, 0x4e, 0x55, 0x0, 0x0, 0x53, 0x76, 0x3e, 0x7, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x89ad, 0xf8c1, 0x554e, 0x0, 0x7653, 0x73e, 0x0, 0x0}, v4_int32 = {0xf8c189ad, 0x554e, 0x73e7653, 0x0}, v2_int64 = {0x554ef8c189ad, 0x73e7653}, uint128 = 0x73e76530000554ef8c189ad}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x8997, 0xfa6a, 0xaf57, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8997, 0xfa6a, 0xaf57, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfa6a8997, 0xaf57, 0x0, 0x0}, v2_double = {0xaf57fa6a8997, 0x0}, v16_int8 = {0x97, 0x89, 0x6a, 0xfa, 0x57, 0xaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8997, 0xfa6a, 0xaf57, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfa6a8997, 0xaf57, 0x0, 0x0}, v2_int64 = {0xaf57fa6a8997, 0x0}, uint128 = 0xaf57fa6a8997}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x555555905ea8` and is now `0x5555559c7830`. `rsi` was `0x555558043300` and is now `0x55555803e9d0`. `rdi` was `0x555558043300` and is now `0x7fffebd32010`. `r8` was `0x5555580a4be0` and is now `0x7fffebd32010`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd368` and is now `0x7fffebddc1c8`. `r11` was `0x3f800000` and is now `0x7c7f`. `rip` was `0x555555562cd6` and is now `0x555555562cdb`. The instruction is 5 bytes long (`e8 7c 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 131 of 844, line 139: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562cdb <main.main_Doors+45>:    call   0x55555556607a <Stop_View>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ce0     <main.main_Doors+50>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7` and is now `0x7ffff5fde2c8`. `rdx` was `0x5555559c7830` and is now `0x7ffff47a32cd`. `rsi` was `0x55555803e9d0` and is now `0xb44`. `r8` was `0x7fffebd32010` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x7c7f` and is now `0x5555579562a0`. `rip` was `0x555555562cdb` and is now `0x555555562ce0`. The instruction is 5 bytes long (`e8 9a 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 132 of 844, line 140: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562ce0 <main.main_Doors+50>:    call   0x555555564f44 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x198dd            104669               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ce5     <main.main_Doors+55>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x8170, 0x8c80, 0x5eb, 0x3fe0, 0x6af0, 0x6e97, 0xb4c6, 0x3fe1}, v8_half = {0x8170, 0x8c80, 0x5eb, 0x3fe0, 0x6af0, 0x6e97, 0xb4c6, 0x3fe1}, v4_float = {0x8c808170, 0x3fe005eb, 0x6e976af0, 0x3fe1b4c6}, v2_double = {0x3fe005eb8c808170, 0x3fe1b4c66e976af0}, v16_int8 = {0x70, 0x81, 0x80, 0x8c, 0xeb, 0x5, 0xe0, 0x3f, 0xf0, 0x6a, 0x97, 0x6e, 0xc6, 0xb4, 0xe1, 0x3f}, v8_int16 = {0x8170, 0x8c80, 0x5eb, 0x3fe0, 0x6af0, 0x6e97, 0xb4c6, 0x3fe1}, v4_int32 = {0x8c808170, 0x3fe005eb, 0x6e976af0, 0x3fe1b4c6}, v2_int64 = {0x3fe005eb8c808170, 0x3fe1b4c66e976af0}, uint128 = 0x3fe1b4c66e976af03fe005eb8c808170}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x6af0, 0x6e97, 0xb4c6, 0x3fe1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6af0, 0x6e97, 0xb4c6, 0x3fe1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x6e976af0, 0x3fe1b4c6, 0x0, 0x0}, v2_double = {0x3fe1b4c66e976af0, 0x0}, v16_int8 = {0xf0, 0x6a, 0x97, 0x6e, 0xc6, 0xb4, 0xe1, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6af0, 0x6e97, 0xb4c6, 0x3fe1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x6e976af0, 0x3fe1b4c6, 0x0, 0x0}, v2_int64 = {0x3fe1b4c66e976af0, 0x0}, uint128 = 0x3fe1b4c66e976af0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7ffff5fde2c8` and is now `0x198dd`. `rdx` was `0x7ffff47a32cd` and is now `0x1`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555559d9de0`. `r8` was `0xb44` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x5555579562a0` and is now `0x7ffff7d00740`. `rip` was `0x555555562ce0` and is now `0x555555562ce5`. The instruction is 5 bytes long (`e8 5f 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 133 of 844, line 141: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562ce5 <main.main_Doors+55>:    jmp    0x555555562c5c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x198dd            104669                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c5c     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562ce5` and is now `0x555555562c5c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 844, line 113: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c5c <main.main_Next>:    call   0x555555564f05 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5d0     140737488348624        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c61     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe630, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe630, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe630, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_double = {0x7fffffffe630, 0x7ffff4dbeb48}, v16_int8 = {0x30, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x48, 0xeb, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe630, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe630, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_int64 = {0x7fffffffe630, 0x7ffff4dbeb48}, uint128 = 0x7ffff4dbeb4800007fffffffe630}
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
xmm7           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffffff, 0xffffffffffffffff}, v16_int8 = {0xff <repeats 16 times>}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffffff, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffffff}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v8_half = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_float = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_double = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_int32 = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_int64 = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, uint128 = 0x3f7f00003f7f00003f7f00003f7f0000}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x198dd` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe5d0`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c5c` and is now `0x555555562c61`. The instruction is 5 bytes long (`e8 a4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 135 of 844, line 114: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c61 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5d0     140737488348624        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c63     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c61` and is now `0x555555562c63`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 844, line 115: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c63 <main.main_Next+7>:    je     0x555555562cea <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5d0     140737488348624        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c69     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c63` and is now `0x555555562c69`. The instruction is 6 bytes long (`0f 84 81 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 844, line 116: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x555555562c69 <main.main_Next+13>:    call   0x555555564c6b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                    * r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x109              265                    r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c6e     <main.main_Next+18>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x109`. `rdi` was `0x7fffebd4d3ac` and is now `0x109`. `r10` was `0x7fffffffe5d0` and is now `0x5555556e208c`. `r11` was `0x1` and is now `0x5`. `rip` was `0x555555562c69` and is now `0x555555562c6e`. The instruction is 5 bytes long (`e8 fd 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 138 of 844, line 117: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x555555562c6e <main.main_Next+18>:    call   0x555555564d35 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                      r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
* rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x44               68                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c73     <main.main_Next+23>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x109` and is now `0x44`. `rdi` was `0x109` and is now `0x44`. `rip` was `0x555555562c6e` and is now `0x555555562c73`. The instruction is 5 bytes long (`e8 c2 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 139 of 844, line 118: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c73 <main.main_Next+23>:    lea    rdi,[rip+0x18274a]        # 0x5555556e53c4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                      r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c7a     <main.main_Next+30>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53c4` goes into `rdi`.
- **Registers:**  `rdi` was `0x44` and is now `0x5555556e53c4`. `rip` was `0x555555562c73` and is now `0x555555562c7a`. The instruction is 7 bytes long (`48 8d 3d 4a 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 140 of 844, line 119: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x555555562c7a <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x32d332]        # 0x55555588ffb4
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                      r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c82     <main.main_Next+38>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb4`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c7a` and is now `0x555555562c82`. The instruction is 8 bytes long (`f3 0f 10 05 32 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 141 of 844, line 120: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x555555562c82 <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x32d32e]        # 0x55555588ffb8
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x2                2                      r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c8a     <main.main_Next+46>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb8`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c82` and is now `0x555555562c8a`. The instruction is 8 bytes long (`f3 0f 10 0d 2e d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 142 of 844, line 121: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x555555562c8a <main.main_Next+46>:    call   0x55555556520a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555557978990     93825030130064         ss     0x2b               43
* rcx 0x43400000         1128267776             r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c8f     <main.main_Next+51>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x2` and is now `0x43400000`. `r10` was `0x5555556e208c` and is now `0x555557978990`. `rip` was `0x555555562c8a` and is now `0x555555562c8f`. The instruction is 5 bytes long (`e8 7b 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 143 of 844, line 122: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c8f <main.main_Next+51>:    lea    rdi,[rip+0x18272e]        # 0x5555556e53c4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978990     93825030130064         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c96     <main.main_Next+58>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53c4` goes into `rdi`.
- **Registers:**  `rip` was `0x555555562c8f` and is now `0x555555562c96`. The instruction is 7 bytes long (`48 8d 3d 2e 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 844, line 123: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x555555562c96 <main.main_Next+58>:    call   0x555555565277 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978990     93825030130064         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c9b     <main.main_Next+63>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x242              [ ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c96` and is now `0x555555562c9b`. The instruction is 5 bytes long (`e8 dc 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 145 of 844, line 124: `mov edi, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c9b <main.main_Next+63>:    mov    edi,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978990     93825030130064         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ca0     <main.main_Next+68>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It puts the number 69 (in hex `0x45`) into `edi`. That fills 4 bytes. Before, `edi` held `0x556e53c4`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x5555556e53c4` and is now `0x45`. `rip` was `0x555555562c9b` and is now `0x555555562ca0`. The instruction is 5 bytes long (`bf 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 844, line 125: `call IsKeyPressed wrt ..plt`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x555555562ca0 <main.main_Next+68>:    call   0x555555562de6 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ca5     <main.main_Next+73>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyPressed wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x555557978990` and is now `0x5555556e208c`. `rip` was `0x555555562ca0` and is now `0x555555562ca5`. The instruction is 5 bytes long (`e8 41 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 147 of 844, line 126: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562ca5 <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562ca7     <main.main_Next+75>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562ca5` and is now `0x555555562ca7`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 844, line 127: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562ca7 <main.main_Next+75>:    je     0x555555562cae <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cae     <main.main_Doors>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562ca7` and is now `0x555555562cae`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 149 of 844, line 130: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x555555562cae <main.main_Doors>:    call   0x555555563387 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e208c     93824993861772         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cb3     <main.main_Doors+5>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562cae` and is now `0x555555562cb3`. The instruction is 5 bytes long (`e8 d4 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 150 of 844, line 131: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x555555562cb3 <main.main_Doors+5>:    call   0x5555555659e8 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e565c     93824993875548         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8e8     140737488349416        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555890758     93824995624792         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe860     0x7fffffffe860         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562cb8     <main.main_Doors+10>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7c0:    0x0000000000000001    0x00007fffffffe8e8
0x7fffffffe7d0:    0x00000001ffffe8f8    0x0000555555562bd0
0x7fffffffe7e0:    0x00007fffffffe810    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5556, 0x3ed5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x3ed5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed55556, 0x0, 0x0, 0x0}, v2_double = {0x3ed55556, 0x0}, v16_int8 = {0x56, 0x55, 0xd5, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x3ed5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed55556, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed55556, 0x0}, uint128 = 0x3ed55556}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x49044000, 0x0, 0x0, 0x0}, v2_double = {0x49044000, 0x0}, v16_int8 = {0x0, 0x40, 0x4, 0x49, 0x0 <repeats 12 times>}, v8_int16 = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x49044000, 0x0, 0x0, 0x0}, v2_int64 = {0x49044000, 0x0}, uint128 = 0x49044000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4543868, 0x0, 0x0, 0x0}, v2_double = {0xc4543868, 0x0}, v16_int8 = {0x68, 0x38, 0x54, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4543868, 0x0, 0x0, 0x0}, v2_int64 = {0xc4543868, 0x0}, uint128 = 0xc4543868}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3f20000, 0x0, 0x0, 0x0}, v2_double = {0xc3f20000, 0x0}, v16_int8 = {0x0, 0x0, 0xf2, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3f20000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3f20000, 0x0}, uint128 = 0xc3f20000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4380000, 0x0, 0x0, 0x0}, v2_double = {0xc4380000, 0x0}, v16_int8 = {0x0, 0x0, 0x38, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4380000, 0x0, 0x0, 0x0}, v2_int64 = {0xc4380000, 0x0}, uint128 = 0xc4380000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x45` and is now `0x555555890758`. `r10` was `0x5555556e208c` and is now `0x5555556e565c`. `rip` was `0x555555562cb3` and is now `0x555555562cb8`. The instruction is 5 bytes long (`e8 30 2d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 72 to 150 of the 844 steps of `things`.** You find all of them in the extra book [63-things.pdf](../textbook/steps/63-things.pdf).

---

## More Programs

The extra book [63-things.pdf](../textbook/steps/63-things.pdf) shows the steps of the other programs of this chapter, too: `barrels` (298), `broken` (844), `fixed` (844), `magnet` (132), `smoke` (104), `turn` (95).

[Back to Week 91](WEEK091.md)
