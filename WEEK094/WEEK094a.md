# Week 94a: Every Line and Every Step in GDB

This is the second notebook of [Week 94](WEEK094.md), *An Enemy That Thinks: Hunting, Aiming and Pain*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 93a](../WEEK093/WEEK093a.md) has stopped. There you also find the source code of `fight`, and the way into `gdb`.

#### Step 53 of 114, line 161: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x555555562cea <main.main_Doors+45>:    call   0x555555565948 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd3b8     93824996070328         ss     0x2b               43
  rcx 0xff               255                  * r11 0x3f800000         1065353216             ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x5555580432b0     93825037251248         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cef     <main.main_Doors+50>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475bfff, 0x0, 0x0, 0x0}, v2_double = {0x4475bfff, 0x0}, v16_int8 = {0xff, 0xbf, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475bfff, 0x0, 0x0, 0x0}, v2_int64 = {0x4475bfff, 0x0}, uint128 = 0x4475bfff}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4257fc18, 0x0, 0x0, 0x0}, v2_double = {0x4257fc18, 0x0}, v16_int8 = {0x18, 0xfc, 0x57, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4257fc18, 0x0, 0x0, 0x0}, v2_int64 = {0x4257fc18, 0x0}, uint128 = 0x4257fc18}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x5555558fd408` and is now `0x3f800000`. `rip` was `0x555555562cea` and is now `0x555555562cef`. The instruction is 5 bytes long (`e8 59 2c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 114, line 162: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x555555562cef <main.main_Doors+50>:    call   0x5555555644a7 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7                7                    * r11 0x7c7f             31871                  ds     0x0                0
* rdx 0x555555a3fad0     93824997391056         r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x55555803e970     93825037232496         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cf4     <main.main_Doors+55>   gs_base 0x0                0
* r8  0x7fffebd32010     140737149870096      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8081, 0x3f00, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8081, 0x3f00, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f008081, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f8000003f008081, 0x0}, v16_int8 = {0x81, 0x80, 0x0, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8081, 0x3f00, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f008081, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f8000003f008081, 0x0}, uint128 = 0x3f8000003f008081}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x16, 0x0, 0x16, 0x0, 0x16, 0x0, 0x16, 0x0}, v8_half = {0x16, 0x0, 0x16, 0x0, 0x16, 0x0, 0x16, 0x0}, v4_float = {0x16, 0x16, 0x16, 0x16}, v2_double = {0x1600000016, 0x1600000016}, v16_int8 = {0x16, 0x0, 0x0, 0x0, 0x16, 0x0, 0x0, 0x0, 0x16, 0x0, 0x0, 0x0, 0x16, 0x0, 0x0, 0x0}, v8_int16 = {0x16, 0x0, 0x16, 0x0, 0x16, 0x0, 0x16, 0x0}, v4_int32 = {0x16, 0x16, 0x16, 0x16}, v2_int64 = {0x1600000016, 0x1600000016}, uint128 = 0x16000000160000001600000016}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x689e, 0x4585, 0x83c8, 0x4421, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v8_half = {0x689e, 0x4585, 0x83c8, 0x4421, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_float = {0x4585689e, 0x442183c8, 0x3f8ba2e4, 0xbcba2e37}, v2_double = {0x442183c84585689e, 0xbcba2e373f8ba2e4}, v16_int8 = {0x9e, 0x68, 0x85, 0x45, 0xc8, 0x83, 0x21, 0x44, 0xe4, 0xa2, 0x8b, 0x3f, 0x37, 0x2e, 0xba, 0xbc}, v8_int16 = {0x689e, 0x4585, 0x83c8, 0x4421, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_int32 = {0x4585689e, 0x442183c8, 0x3f8ba2e4, 0xbcba2e37}, v2_int64 = {0x442183c84585689e, 0xbcba2e373f8ba2e4}, uint128 = 0xbcba2e373f8ba2e4442183c84585689e}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x7fe5, 0x4589, 0x83c8, 0x4421, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v8_half = {0x7fe5, 0x4589, 0x83c8, 0x4421, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_float = {0x45897fe5, 0x442183c8, 0x3f8ba2e4, 0xbcba2e37}, v2_double = {0x442183c845897fe5, 0xbcba2e373f8ba2e4}, v16_int8 = {0xe5, 0x7f, 0x89, 0x45, 0xc8, 0x83, 0x21, 0x44, 0xe4, 0xa2, 0x8b, 0x3f, 0x37, 0x2e, 0xba, 0xbc}, v8_int16 = {0x7fe5, 0x4589, 0x83c8, 0x4421, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_int32 = {0x45897fe5, 0x442183c8, 0x3f8ba2e4, 0xbcba2e37}, v2_int64 = {0x442183c845897fe5, 0xbcba2e373f8ba2e4}, uint128 = 0xbcba2e373f8ba2e4442183c845897fe5}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x8081, 0x3f00, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x8081, 0x3f00, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x3f008081, 0x0, 0x3f800000, 0x0}, v2_double = {0x3f008081, 0x3f800000}, v16_int8 = {0x81, 0x80, 0x0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8081, 0x3f00, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x3f008081, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x3f008081, 0x3f800000}, uint128 = 0x3f800000000000003f008081}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x689e, 0x4585, 0xc987, 0x4478, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v8_half = {0x689e, 0x4585, 0xc987, 0x4478, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_float = {0x4585689e, 0x4478c987, 0x3f8ba2e4, 0xbcba2e37}, v2_double = {0x4478c9874585689e, 0xbcba2e373f8ba2e4}, v16_int8 = {0x9e, 0x68, 0x85, 0x45, 0x87, 0xc9, 0x78, 0x44, 0xe4, 0xa2, 0x8b, 0x3f, 0x37, 0x2e, 0xba, 0xbc}, v8_int16 = {0x689e, 0x4585, 0xc987, 0x4478, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_int32 = {0x4585689e, 0x4478c987, 0x3f8ba2e4, 0xbcba2e37}, v2_int64 = {0x4478c9874585689e, 0xbcba2e373f8ba2e4}, uint128 = 0xbcba2e373f8ba2e44478c9874585689e}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x4424, 0xbfff, 0x4475, 0x0, 0x4280, 0x0, 0x0}, v8_half = {0x0, 0x4424, 0xbfff, 0x4475, 0x0, 0x4280, 0x0, 0x0}, v4_float = {0x44240000, 0x4475bfff, 0x42800000, 0x0}, v2_double = {0x4475bfff44240000, 0x42800000}, v16_int8 = {0x0, 0x0, 0x24, 0x44, 0xff, 0xbf, 0x75, 0x44, 0x0, 0x0, 0x80, 0x42, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4424, 0xbfff, 0x4475, 0x0, 0x4280, 0x0, 0x0}, v4_int32 = {0x44240000, 0x4475bfff, 0x42800000, 0x0}, v2_int64 = {0x4475bfff44240000, 0x42800000}, uint128 = 0x428000004475bfff44240000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x4424, 0x0, 0x4424, 0x4001, 0x447a, 0x4001, 0x447a}, v8_half = {0x0, 0x4424, 0x0, 0x4424, 0x4001, 0x447a, 0x4001, 0x447a}, v4_float = {0x44240000, 0x44240000, 0x447a4001, 0x447a4001}, v2_double = {0x4424000044240000, 0x447a4001447a4001}, v16_int8 = {0x0, 0x0, 0x24, 0x44, 0x0, 0x0, 0x24, 0x44, 0x1, 0x40, 0x7a, 0x44, 0x1, 0x40, 0x7a, 0x44}, v8_int16 = {0x0, 0x4424, 0x0, 0x4424, 0x4001, 0x447a, 0x4001, 0x447a}, v4_int32 = {0x44240000, 0x44240000, 0x447a4001, 0x447a4001}, v2_int64 = {0x4424000044240000, 0x447a4001447a4001}, uint128 = 0x447a4001447a40014424000044240000}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f80000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f80000000000000, 0x0}, uint128 = 0x3f80000000000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905f08` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x555555905f08` and is now `0x555555a3fad0`. `rsi` was `0x5555580432b0` and is now `0x55555803e970`. `rdi` was `0x5555580432b0` and is now `0x7fffebd32010`. `r8` was `0x5555580a4b30` and is now `0x7fffebd32010`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd3b8` and is now `0x7fffebddc1c8`. `r11` was `0x3f800000` and is now `0x7c7f`. `rip` was `0x555555562cef` and is now `0x555555562cf4`. The instruction is 5 bytes long (`e8 b3 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 114, line 163: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562cf4 <main.main_Doors+55>:    call   0x5555555660ca <Stop_View>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cf9     <main.main_Doors+60>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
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
- **Registers:**  `rcx` was `0x7` and is now `0x7ffff5fde2c8`. `rdx` was `0x555555a3fad0` and is now `0x7ffff47a32cd`. `rsi` was `0x55555803e970` and is now `0xb44`. `r8` was `0x7fffebd32010` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x7c7f` and is now `0x555557956280`. `rip` was `0x555555562cf4` and is now `0x555555562cf9`. The instruction is 5 bytes long (`e8 d1 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 114, line 164: `call Draw_Weapon`

*the weapon in the hand*

```text
(gdb) x/i $rip
=> 0x555555562cf9 <main.main_Doors+60>:    call   0x555555566dbd <Draw_Weapon>
(gdb) nexti
(gdb) info registers
* rax 0x555555905f08     93824996105992         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887ffc     93824995590140         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd710     93824996071184         ds     0x0                0
* rdx 0x555555905f08     93824996105992         r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
* rdi 0x5555580432b0     93825037251248         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cfe     <main.main_Doors+65>   gs_base 0x0                0
* r8  0x5555580a4b30     93825037650736       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
```

- **What:** It calls a function that we did not write: `Draw_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x555555905f08`. `rcx` was `0x7ffff5fde2c8` and is now `0xff`. `rdx` was `0x7ffff47a32cd` and is now `0x555555905f08`. `rsi` was `0xb44` and is now `0x5555580432b0`. `rdi` was `0x7fffebd32010` and is now `0x5555580432b0`. `r8` was `0xb44` and is now `0x5555580a4b30`. `r10` was `0x7fffebddc1c8` and is now `0x555555887ffc`. `r11` was `0x555557956280` and is now `0x5555558fd710`. `rip` was `0x555555562cf9` and is now `0x555555562cfe`. The instruction is 5 bytes long (`e8 bf 40 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 114, line 165: `mov edx, [Health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x555555562cfe <main.main_Doors+65>:    mov    edx,DWORD PTR [rip+0x18234c]        # 0x5555556e5050
(gdb) x/4xb 0x5555556e5050
0x5555556e5050:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555887ffc     93824995590140         ss     0x2b               43
  rcx 0xff               255                    r11 0x5555558fd710     93824996071184         ds     0x0                0
* rdx 0x64               100                    r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x5555580432b0     93825037251248         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d04     <main.main_Doors+71>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e5050
0x5555556e5050:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e5050`. It copies 4 bytes from the memory at `[Health]` into `edx`. The number is 100 (in hex `0x64`). Before, `edx` held `0x55905f08`. That old number is gone now. The memory at `[Health]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905f08` and is now `0x64`. `rip` was `0x555555562cfe` and is now `0x555555562d04`. The instruction is 6 bytes long (`8b 15 4c 23 18 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e5050`: `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 58 of 114, line 166: `lea rdi, [Written]`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x555555562d04 <main.main_Doors+71>:    lea    rdi,[rip+0x184309]        # 0x5555556e7014
(gdb) stepi
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555887ffc     93824995590140         ss     0x2b               43
  rcx 0xff               255                    r11 0x5555558fd710     93824996071184         ds     0x0                0
  rdx 0x64               100                    r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e7014     93824993882132         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d0b     <main.main_Doors+78>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e7014` goes into `rdi`.
- **Registers:**  `rdi` was `0x5555580432b0` and is now `0x5555556e7014`. `rip` was `0x555555562d04` and is now `0x555555562d0b`. The instruction is 7 bytes long (`48 8d 3d 09 43 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 114, line 167: `lea rsi, [Form]`

*load address of the form*

```text
(gdb) x/i $rip
=> 0x555555562d0b <main.main_Doors+78>:    lea    rsi,[rip+0x17f350]        # 0x5555556e2062
(gdb) stepi
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555887ffc     93824995590140         ss     0x2b               43
  rcx 0xff               255                    r11 0x5555558fd710     93824996071184         ds     0x0                0
  rdx 0x64               100                    r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x5555556e2062     93824993861730         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e7014     93824993882132         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d12     <main.main_Doors+85>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2062` goes into `rsi`. This is the address of `Form`.
- **Registers:**  `rsi` was `0x5555580432b0` and is now `0x5555556e2062`. `rip` was `0x555555562d0b` and is now `0x555555562d12`. The instruction is 7 bytes long (`48 8d 35 50 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 114, line 168: `call sprintf wrt ..plt`

*write the line into memory*

```text
(gdb) x/i $rip
=> 0x555555562d12 <main.main_Doors+85>:    call   0x55555555c480 <sprintf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x5555556e206b     93824993861739         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe630     140737488348720        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d17     <main.main_Doors+90>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xffff, 0xffff, 0xff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xffff, 0xff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffffff, 0xff0000ff, 0x0, 0x0}, v2_double = {0xff0000ffffffffff, 0x0}, v16_int8 = {0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xffff, 0xffff, 0xff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffffff, 0xff0000ff, 0x0, 0x0}, v2_int64 = {0xff0000ffffffffff, 0x0}, uint128 = 0xff0000ffffffffff}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xffff, 0xffff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffffff, 0xff00ffff, 0x0, 0x0}, v2_double = {0xff00ffffffffffff, 0x0}, v16_int8 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffffff, 0xff00ffff, 0x0, 0x0}, v2_int64 = {0xff00ffffffffffff, 0x0}, uint128 = 0xff00ffffffffffff}
```

- **What:** It calls a function that we did not write: `sprintf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905f08` and is now `0xa`. `rcx` was `0xff` and is now `0x0`. `rdx` was `0x64` and is now `0x0`. `rsi` was `0x5555556e2062` and is now `0x5555556e206b`. `rdi` was `0x5555556e7014` and is now `0x7fffffffe630`. `r8` was `0x5555580a4b30` and is now `0x0`. `r10` was `0x555555887ffc` and is now `0x1`. `r11` was `0x5555558fd710` and is now `0x0`. `rip` was `0x555555562d12` and is now `0x555555562d17`. The instruction is 5 bytes long (`e8 69 97 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 114, line 169: `lea rdi, [Written]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555562d17 <main.main_Doors+90>:    lea    rdi,[rip+0x1842f6]        # 0x5555556e7014
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x5555556e206b     93824993861739         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e7014     93824993882132         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d1e     <main.main_Doors+97>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e7014` goes into `rdi`.
- **Registers:**  `rdi` was `0x7fffffffe630` and is now `0x5555556e7014`. `rip` was `0x555555562d17` and is now `0x555555562d1e`. The instruction is 7 bytes long (`48 8d 3d f6 42 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 114, line 170: `mov esi, 20`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562d1e <main.main_Doors+97>:    mov    esi,0x14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e7014     93824993882132         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d23     <main.main_Doors+10…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It puts the number 20 (in hex `0x14`) into `esi`. That fills 4 bytes. Before, `esi` held `0x556e206b`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x5555556e206b` and is now `0x14`. `rip` was `0x555555562d1e` and is now `0x555555562d23`. The instruction is 5 bytes long (`be 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 114, line 171: `mov edx, 16`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562d23 <main.main_Doors+102>:    mov    edx,0x10
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x10               16                     r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e7014     93824993882132         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d28     <main.main_Doors+10…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It puts the number 16 (in hex `0x10`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x10`. `rip` was `0x555555562d23` and is now `0x555555562d28`. The instruction is 5 bytes long (`ba 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 114, line 172: `mov ecx, 20`

*load the size*

```text
(gdb) x/i $rip
=> 0x555555562d28 <main.main_Doors+107>:    mov    ecx,0x14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x14               20                     r11 0x0                0                      ds     0x0                0
  rdx 0x10               16                     r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e7014     93824993882132         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d2d     <main.main_Doors+11…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It puts the number 20 (in hex `0x14`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x14`. `rip` was `0x555555562d28` and is now `0x555555562d2d`. The instruction is 5 bytes long (`b9 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 114, line 173: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562d2d <main.main_Doors+112>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x14               20                     r11 0x0                0                      ds     0x0                0
  rdx 0x10               16                     r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e7014     93824993882132         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d33     <main.main_Doors+11…   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x0` and is now `0xff88ff39`. `rip` was `0x555555562d2d` and is now `0x555555562d33`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 114, line 174: `call DrawText wrt ..plt`

*draw the text*

```text
(gdb) x/i $rip
=> 0x555555562d33 <main.main_Doors+118>:    call   0x555555635d20 <DrawText>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x555557971a50     93825030101584         cs     0x33               51
  rbx 0x0                0                    * r10 0xff88ff39         4287168313             ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x5555580419b0     93825037244848         r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905f08     93824996105992         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d38     <main.main_Doors+12…   gs_base 0x0                0
* r8  0x5555580a4b30     93825037650736       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42cc0000, 0x0, 0x0, 0x0}, v2_double = {0x42cc0000, 0x0}, v16_int8 = {0x0, 0x0, 0xcc, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42cc0000, 0x0, 0x0, 0x0}, v2_int64 = {0x42cc0000, 0x0}, uint128 = 0x42cc0000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41800000, 0x0, 0x0, 0x0}, v2_double = {0x41800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41800000, 0x0, 0x0, 0x0}, v2_int64 = {0x41800000, 0x0}, uint128 = 0x41800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe281, 0x0}, v16_int8 = {0x81, 0xe2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe281, 0x0}, uint128 = 0xbf7fe281}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3db00000, 0x0, 0x0, 0x0}, v2_double = {0x3db00000, 0x0}, v16_int8 = {0x0, 0x0, 0xb0, 0x3d, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3db00000, 0x0, 0x0, 0x0}, v2_int64 = {0x3db00000, 0x0}, uint128 = 0x3db00000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x42ac, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42ac, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42ac0000, 0x0, 0x0, 0x0}, v2_double = {0x42ac0000, 0x0}, v16_int8 = {0x0, 0x0, 0xac, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42ac, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42ac0000, 0x0, 0x0, 0x0}, v2_int64 = {0x42ac0000, 0x0}, uint128 = 0x42ac0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x42f0, 0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42f0, 0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42f00000, 0x41a00000, 0x0, 0x0}, v2_double = {0x41a0000042f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x42, 0x0, 0x0, 0xa0, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x42f0, 0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42f00000, 0x41a00000, 0x0, 0x0}, v2_int64 = {0x41a0000042f00000, 0x0}, uint128 = 0x41a0000042f00000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x42dc, 0x0, 0x4180, 0x0, 0x0, 0x0, 0x4180}, v8_half = {0x0, 0x42dc, 0x0, 0x4180, 0x0, 0x0, 0x0, 0x4180}, v4_float = {0x42dc0000, 0x41800000, 0x0, 0x41800000}, v2_double = {0x4180000042dc0000, 0x4180000000000000}, v16_int8 = {0x0, 0x0, 0xdc, 0x42, 0x0, 0x0, 0x80, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x41}, v8_int16 = {0x0, 0x42dc, 0x0, 0x4180, 0x0, 0x0, 0x0, 0x4180}, v4_int32 = {0x42dc0000, 0x41800000, 0x0, 0x41800000}, v2_int64 = {0x4180000042dc0000, 0x4180000000000000}, uint128 = 0x41800000000000004180000042dc0000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0}, v8_half = {0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0}, v4_float = {0x41a00000, 0x41a00000, 0x41a00000, 0x41a00000}, v2_double = {0x41a0000041a00000, 0x41a0000041a00000}, v16_int8 = {0x0, 0x0, 0xa0, 0x41, 0x0, 0x0, 0xa0, 0x41, 0x0, 0x0, 0xa0, 0x41, 0x0, 0x0, 0xa0, 0x41}, v8_int16 = {0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0}, v4_int32 = {0x41a00000, 0x41a00000, 0x41a00000, 0x41a00000}, v2_int64 = {0x41a0000041a00000, 0x41a0000041a00000}, uint128 = 0x41a0000041a0000041a0000041a00000}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x4120, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x4120, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x41200000, 0x0, 0x0}, v2_double = {0x4120000040a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0, 0x0, 0x20, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x40a0, 0x0, 0x4120, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x41200000, 0x0, 0x0}, v2_int64 = {0x4120000040a00000, 0x0}, uint128 = 0x4120000040a00000}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41200000, 0x0, 0x0, 0x0}, v2_double = {0x41200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41200000, 0x0, 0x0, 0x0}, v2_int64 = {0x41200000, 0x0}, uint128 = 0x41200000}
```

- **What:** It calls a function that we did not write: `DrawText wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rcx` was `0x14` and is now `0x0`. `rdx` was `0x10` and is now `0x5555580419b0`. `rsi` was `0x14` and is now `0x5555580432b0`. `rdi` was `0x5555556e7014` and is now `0x555555905f08`. `r8` was `0xff88ff39` and is now `0x5555580a4b30`. `r9` was `0x0` and is now `0x555557971a50`. `r10` was `0x1` and is now `0xff88ff39`. `rip` was `0x555555562d33` and is now `0x555555562d38`. The instruction is 5 bytes long (`e8 e8 2f 0d 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 114, line 175: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562d38 <main.main_Doors+123>:    call   0x555555564f94 <Show_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x19f2a            106282               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d3d     <main.main_Doors+12…   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xbec0, 0x439b, 0x2559, 0x3fe9, 0x8dc3, 0x433, 0x9802, 0x3ff9}, v8_half = {0xbec0, 0x439b, 0x2559, 0x3fe9, 0x8dc3, 0x433, 0x9802, 0x3ff9}, v4_float = {0x439bbec0, 0x3fe92559, 0x4338dc3, 0x3ff99802}, v2_double = {0x3fe92559439bbec0, 0x3ff9980204338dc3}, v16_int8 = {0xc0, 0xbe, 0x9b, 0x43, 0x59, 0x25, 0xe9, 0x3f, 0xc3, 0x8d, 0x33, 0x4, 0x2, 0x98, 0xf9, 0x3f}, v8_int16 = {0xbec0, 0x439b, 0x2559, 0x3fe9, 0x8dc3, 0x433, 0x9802, 0x3ff9}, v4_int32 = {0x439bbec0, 0x3fe92559, 0x4338dc3, 0x3ff99802}, v2_int64 = {0x3fe92559439bbec0, 0x3ff9980204338dc3}, uint128 = 0x3ff9980204338dc33fe92559439bbec0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8dc3, 0x433, 0x9802, 0x3ff9, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8dc3, 0x433, 0x9802, 0x3ff9, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4338dc3, 0x3ff99802, 0x0, 0x0}, v2_double = {0x3ff9980204338dc3, 0x0}, v16_int8 = {0xc3, 0x8d, 0x33, 0x4, 0x2, 0x98, 0xf9, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8dc3, 0x433, 0x9802, 0x3ff9, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4338dc3, 0x3ff99802, 0x0, 0x0}, v2_int64 = {0x3ff9980204338dc3, 0x0}, uint128 = 0x3ff9980204338dc3}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xff65, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0xa}, v8_half = {0x0, 0xff65, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0xa}, v4_float = {0xff650000, 0xffffffff, 0x0, 0xa0000}, v2_double = {0xffffffffff650000, 0xa000000000000}, v16_int8 = {0x0, 0x0, 0x65, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xa, 0x0}, v8_int16 = {0x0, 0xff65, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0xa}, v4_int32 = {0xff650000, 0xffffffff, 0x0, 0xa0000}, v2_int64 = {0xffffffffff650000, 0xa000000000000}, uint128 = 0xa000000000000ffffffffff650000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1, 0xf80d, 0xffff, 0xffff, 0x0, 0xffec, 0x0, 0xfff6}, v8_half = {0x1, 0xf80d, 0xffff, 0xffff, 0x0, 0xffec, 0x0, 0xfff6}, v4_float = {0xf80d0001, 0xffffffff, 0xffec0000, 0xfff60000}, v2_double = {0xfffffffff80d0001, 0xfff60000ffec0000}, v16_int8 = {0x1, 0x0, 0xd, 0xf8, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xec, 0xff, 0x0, 0x0, 0xf6, 0xff}, v8_int16 = {0x1, 0xf80d, 0xffff, 0xffff, 0x0, 0xffec, 0x0, 0xfff6}, v4_int32 = {0xf80d0001, 0xffffffff, 0xffec0000, 0xfff60000}, v2_int64 = {0xfffffffff80d0001, 0xfff60000ffec0000}, uint128 = 0xfff60000ffec0000fffffffff80d0001}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0xf772, 0x6d7f, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xf772, 0x6d7f, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7720000, 0x6d7f, 0x0, 0x0}, v2_double = {0x6d7ff7720000, 0x0}, v16_int8 = {0x0, 0x0, 0x72, 0xf7, 0x7f, 0x6d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xf772, 0x6d7f, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7720000, 0x6d7f, 0x0, 0x0}, v2_int64 = {0x6d7ff7720000, 0x0}, uint128 = 0x6d7ff7720000}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x0, 0xffec, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xffec, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffec0000, 0x0, 0x0, 0x0}, v2_double = {0xffec0000, 0x0}, v16_int8 = {0x0, 0x0, 0xec, 0xff, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xffec, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffec0000, 0x0, 0x0, 0x0}, v2_int64 = {0xffec0000, 0x0}, uint128 = 0xffec0000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0x956, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x956, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x9560000, 0x0, 0x0, 0x0}, v2_double = {0x9560000, 0x0}, v16_int8 = {0x0, 0x0, 0x56, 0x9, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x956, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x9560000, 0x0, 0x0, 0x0}, v2_int64 = {0x9560000, 0x0}, uint128 = 0x9560000}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x6d80, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x6d80, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x6d80, 0x0, 0x0}, v2_double = {0x6d8000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x80, 0x6d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x6d80, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x6d80, 0x0, 0x0}, v2_int64 = {0x6d8000000000, 0x0}, uint128 = 0x6d8000000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x19f2a`. `rdx` was `0x5555580419b0` and is now `0x1`. `rsi` was `0x5555580432b0` and is now `0x0`. `rdi` was `0x555555905f08` and is now `0x55555596bd00`. `r8` was `0x5555580a4b30` and is now `0x0`. `r9` was `0x555557971a50` and is now `0x0`. `r10` was `0xff88ff39` and is now `0x0`. `r11` was `0x0` and is now `0x7ffff7d00740`. `rip` was `0x555555562d38` and is now `0x555555562d3d`. The instruction is 5 bytes long (`e8 57 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 114, line 176: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562d3d <main.main_Doors+128>:    jmp    0x555555562c6b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x19f2a            106282                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562c6b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562d3d` and is now `0x555555562c6b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 114, line 135: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c6b <main.main_Next>:    call   0x555555564f55 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe580     140737488348544        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562c70     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe5e0, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe5e0, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe5e0, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_double = {0x7fffffffe5e0, 0x7ffff4dbeb48}, v16_int8 = {0xe0, 0xe5, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x48, 0xeb, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe5e0, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe5e0, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_int64 = {0x7fffffffe5e0, 0x7ffff4dbeb48}, uint128 = 0x7ffff4dbeb4800007fffffffe5e0}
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
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v8_half = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_float = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_double = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_int32 = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_int64 = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, uint128 = 0x3f7f00003f7f00003f7f00003f7f0000}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x19f2a` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x55555596bd00` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe580`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c6b` and is now `0x555555562c70`. The instruction is 5 bytes long (`e8 e5 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 70 of 114, line 136: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c70 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe580     140737488348544        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562c72     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c70` and is now `0x555555562c72`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 114, line 137: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c72 <main.main_Next+7>:    je     0x555555562d42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe580     140737488348544        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562c78     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c72` and is now `0x555555562c78`. The instruction is 6 bytes long (`0f 84 ca 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 114, line 138: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x555555562c78 <main.main_Next+13>:    call   0x555555564cbb <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                    * r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x109              265                    r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562c7d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x109`. `rdi` was `0x7fffebd4d3ac` and is now `0x109`. `r10` was `0x7fffffffe580` and is now `0x5555556e2094`. `r11` was `0x1` and is now `0x2`. `rip` was `0x555555562c78` and is now `0x555555562c7d`. The instruction is 5 bytes long (`e8 3e 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 114, line 139: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Next+18>:    call   0x555555564d85 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x44               68                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562c82     <main.main_Next+23>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x109` and is now `0x44`. `rdi` was `0x109` and is now `0x44`. `rip` was `0x555555562c7d` and is now `0x555555562c82`. The instruction is 5 bytes long (`e8 03 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 74 of 114, line 140: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c82 <main.main_Next+23>:    lea    rdi,[rip+0x18274b]        # 0x5555556e53d4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e53d4     93824993874900         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562c89     <main.main_Next+30>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53d4` goes into `rdi`.
- **Registers:**  `rdi` was `0x44` and is now `0x5555556e53d4`. `rip` was `0x555555562c82` and is now `0x555555562c89`. The instruction is 7 bytes long (`48 8d 3d 4b 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 114, line 141: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x555555562c89 <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x32d373]        # 0x555555890004
(gdb) x/4xb 0x555555890004
0x555555890004:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53d4     93824993874900         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562c91     <main.main_Next+38>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555890004
0x555555890004:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555890004`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c89` and is now `0x555555562c91`. The instruction is 8 bytes long (`f3 0f 10 05 73 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555890004`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 76 of 114, line 142: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x555555562c91 <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x32d36f]        # 0x555555890008
(gdb) x/4xb 0x555555890008
0x555555890008:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53d4     93824993874900         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562c99     <main.main_Next+46>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555890008
0x555555890008:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555890008`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c91` and is now `0x555555562c99`. The instruction is 8 bytes long (`f3 0f 10 0d 6f d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555890008`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 77 of 114, line 143: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x555555562c99 <main.main_Next+46>:    call   0x55555556525a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555557978970     93825030130032         ss     0x2b               43
* rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53d4     93824993874900         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562c9e     <main.main_Next+51>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x2` and is now `0x43400000`. `r10` was `0x5555556e2094` and is now `0x555557978970`. `rip` was `0x555555562c99` and is now `0x555555562c9e`. The instruction is 5 bytes long (`e8 bc 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 78 of 114, line 144: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c9e <main.main_Next+51>:    lea    rdi,[rip+0x18272f]        # 0x5555556e53d4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978970     93825030130032         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53d4     93824993874900         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562ca5     <main.main_Next+58>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53d4` goes into `rdi`.
- **Registers:**  `rip` was `0x555555562c9e` and is now `0x555555562ca5`. The instruction is 7 bytes long (`48 8d 3d 2f 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 114, line 145: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x555555562ca5 <main.main_Next+58>:    call   0x5555555652c7 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978970     93825030130032         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53d4     93824993874900         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562caa     <main.main_Next+63>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x242              [ ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562ca5` and is now `0x555555562caa`. The instruction is 5 bytes long (`e8 1d 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 80 of 114, line 146: `mov edi, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562caa <main.main_Next+63>:    mov    edi,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978970     93825030130032         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562caf     <main.main_Next+68>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It puts the number 69 (in hex `0x45`) into `edi`. That fills 4 bytes. Before, `edi` held `0x556e53d4`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x5555556e53d4` and is now `0x45`. `rip` was `0x555555562caa` and is now `0x555555562caf`. The instruction is 5 bytes long (`bf 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 114, line 147: `call IsKeyPressed wrt ..plt`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x555555562caf <main.main_Next+68>:    call   0x555555562e36 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cb4     <main.main_Next+73>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyPressed wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x555557978970` and is now `0x5555556e2094`. `rip` was `0x555555562caf` and is now `0x555555562cb4`. The instruction is 5 bytes long (`e8 82 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 82 of 114, line 148: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562cb4 <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cb6     <main.main_Next+75>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562cb4` and is now `0x555555562cb6`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 114, line 149: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562cb6 <main.main_Next+75>:    je     0x555555562cbd <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cbd     <main.main_Doors>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562cb6` and is now `0x555555562cbd`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 114, line 152: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x555555562cbd <main.main_Doors>:    call   0x5555555633d7 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cc2     <main.main_Doors+5>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562cbd` and is now `0x555555562cc2`. The instruction is 5 bytes long (`e8 15 07 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 85 of 114, line 153: `call Step_Weapon`

*choose and shoot*

```text
(gdb) x/i $rip
=> 0x555555562cc2 <main.main_Doors+5>:    call   0x555555566d39 <Step_Weapon>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cc7     <main.main_Doors+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Step_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x45` and is now `0x0`. `rip` was `0x555555562cc2` and is now `0x555555562cc7`. The instruction is 5 bytes long (`e8 72 40 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 86 of 114, line 154: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x555555562cc7 <main.main_Doors+10>:    call   0x555555565a38 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e566c     93824993875564         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x5555558907a8     93824995624872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562ccc     <main.main_Doors+15>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3e2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3e2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e2aaaab, 0x0, 0x0, 0x0}, v2_double = {0x3e2aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x2a, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3e2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e2aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3e2aaaab, 0x0}, uint128 = 0x3e2aaaab}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4894c800, 0x0, 0x0, 0x0}, v2_double = {0x4894c800, 0x0}, v16_int8 = {0x0, 0xc8, 0x94, 0x48, 0x0 <repeats 12 times>}, v8_int16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4894c800, 0x0, 0x0, 0x0}, v2_int64 = {0x4894c800, 0x0}, uint128 = 0x4894c800}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc42302fe, 0x0, 0x0, 0x0}, v2_double = {0xc42302fe, 0x0}, v16_int8 = {0xfe, 0x2, 0x23, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc42302fe, 0x0, 0x0, 0x0}, v2_int64 = {0xc42302fe, 0x0}, uint128 = 0xc42302fe}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_double = {0xc3ca0000, 0x0}, v16_int8 = {0x0, 0x0, 0xca, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3ca0000, 0x0}, uint128 = 0xc3ca0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc40a0000, 0x0, 0x0, 0x0}, v2_double = {0xc40a0000, 0x0}, v16_int8 = {0x0, 0x0, 0xa, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc40a0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc40a0000, 0x0}, uint128 = 0xc40a0000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x0` and is now `0x5555558907a8`. `r10` was `0x5555556e2094` and is now `0x5555556e566c`. `rip` was `0x555555562cc7` and is now `0x555555562ccc`. The instruction is 5 bytes long (`e8 6c 2d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 87 of 114, line 155: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x555555562ccc <main.main_Doors+15>:    call   0x555555564e7f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e566c     93824993875564         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555558907a8     93824995624872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cd1     <main.main_Doors+20>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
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
- **Registers:**  `rip` was `0x555555562ccc` and is now `0x555555562cd1`. The instruction is 5 bytes long (`e8 ae 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 88 of 114, line 156: `call Step_Enemies`

*the enemies live*

```text
(gdb) x/i $rip
=> 0x555555562cd1 <main.main_Doors+20>:    call   0x5555555637d4 <Step_Enemies>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x5555579775b0     93825030124976         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x5555558fd754     93824996071252         r13 0x1                1                      fs     0x0                0
* rdi 0x555557979570     93825030133104         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cd6     <main.main_Doors+25>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x0, 0x0, 0x0}, v2_double = {0x40000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x0, 0x0, 0x0}, v2_int64 = {0x40000000, 0x0}, uint128 = 0x40000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x470a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x470a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x470a0000, 0x0, 0x0, 0x0}, v2_double = {0x470a0000, 0x0}, v16_int8 = {0x0, 0x0, 0xa, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x470a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x470a0000, 0x0, 0x0, 0x0}, v2_int64 = {0x470a0000, 0x0}, uint128 = 0x470a0000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2000, 0x48e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2000, 0x48e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x48e42000, 0x0, 0x0, 0x0}, v2_double = {0x48e42000, 0x0}, v16_int8 = {0x0, 0x20, 0xe4, 0x48, 0x0 <repeats 12 times>}, v8_int16 = {0x2000, 0x48e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x48e42000, 0x0, 0x0, 0x0}, v2_int64 = {0x48e42000, 0x0}, uint128 = 0x48e42000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43740000, 0x0, 0x0, 0x0}, v2_double = {0x43740000, 0x0}, v16_int8 = {0x0, 0x0, 0x74, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43740000, 0x0, 0x0, 0x0}, v2_int64 = {0x43740000, 0x0}, uint128 = 0x43740000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44120000, 0x0, 0x0, 0x0}, v2_double = {0x44120000, 0x0}, v16_int8 = {0x0, 0x0, 0x12, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44120000, 0x0, 0x0, 0x0}, v2_int64 = {0x44120000, 0x0}, uint128 = 0x44120000}
```

- **What:** It calls a function that we did not write: `Step_Enemies`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x43400000` and is now `0x43600000`. `rsi` was `0x44` and is now `0x5555558fd754`. `rdi` was `0x5555558907a8` and is now `0x555557979570`. `r10` was `0x5555556e566c` and is now `0x0`. `r11` was `0x2` and is now `0x5555579775b0`. `rip` was `0x555555562cd1` and is now `0x555555562cd6`. The instruction is 5 bytes long (`e8 fe 0a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 89 of 114, line 157: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562cd6 <main.main_Doors+25>:    call   0x55555556607e <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cdb     <main.main_Doors+30>   gs_base 0x0                0
* r8  0xb44              2884                 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc10888a9}, v2_double = {0x8000000080000000, 0xc10888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x8, 0xc1}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc10888a9}, v2_int64 = {0x8000000080000000, 0xc10888a93fccccfd}, uint128 = 0xc10888a93fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x34, 0x43dc}, v8_half = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x34, 0x43dc}, v4_float = {0x0, 0xbf80001e, 0x0, 0x43dc0034}, v2_double = {0xbf80001e00000000, 0x43dc003400000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x1e, 0x0, 0x80, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x34, 0x0, 0xdc, 0x43}, v8_int16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x34, 0x43dc}, v4_int32 = {0x0, 0xbf80001e, 0x0, 0x43dc0034}, v2_int64 = {0xbf80001e00000000, 0x43dc003400000000}, uint128 = 0x43dc003400000000bf80001e00000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x43600000` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x5555558fd754` and is now `0xb44`. `rdi` was `0x555557979570` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x5555579775b0` and is now `0x555557956280`. `rip` was `0x555555562cd6` and is now `0x555555562cdb`. The instruction is 5 bytes long (`e8 a3 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 90 of 114, line 158: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x555555562cdb <main.main_Doors+30>:    call   0x55555556448b <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x7                7                      r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x555555beb630     93824999142960         r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x55555803e970     93825037232496         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562ce0     <main.main_Doors+35>   gs_base 0x0                0
* r8  0x7fffebddc1c8     140737150566856        eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_double = {0x0, 0xc10888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x8, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_int64 = {0x0, 0xc10888a93fccccfd}, uint128 = 0xc10888a93fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x5`. `rcx` was `0x7ffff5fde2c8` and is now `0x7`. `rdx` was `0x7ffff47a32cd` and is now `0x555555beb630`. `rsi` was `0xb44` and is now `0x55555803e970`. `r8` was `0xb44` and is now `0x7fffebddc1c8`. `rip` was `0x555555562cdb` and is now `0x555555562ce0`. The instruction is 5 bytes long (`e8 ab 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 114, line 159: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562ce0 <main.main_Doors+35>:    call   0x55555556670f <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905f08     93824996105992         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd3b8     93824996070328         ss     0x2b               43
* rcx 0xff               255                    r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x555555905f08     93824996105992         r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555580432b0     93825037251248         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562ce5     <main.main_Doors+40>   gs_base 0x0                0
* r8  0x5555580a4b30     93825037650736       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x5` and is now `0x555555905f08`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x555555beb630` and is now `0x555555905f08`. `rsi` was `0x55555803e970` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555580432b0`. `r8` was `0x7fffebddc1c8` and is now `0x5555580a4b30`. `r10` was `0x0` and is now `0x5555558fd3b8`. `rip` was `0x555555562ce0` and is now `0x555555562ce5`. The instruction is 5 bytes long (`e8 2a 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 92 of 114, line 160: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x555555562ce5 <main.main_Doors+40>:    call   0x555555563dec <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd3b8     93824996070328         ss     0x2b               43
  rcx 0xff               255                  * r11 0x5555558fd408     93824996070408         ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x5555580432b0     93825037251248         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cea     <main.main_Doors+45>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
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
- **Registers:**  `rsi` was `0x0` and is now `0x5555580432b0`. `r11` was `0x555557956280` and is now `0x5555558fd408`. `rip` was `0x555555562ce5` and is now `0x555555562cea`. The instruction is 5 bytes long (`e8 02 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 93 of 114, line 161: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x555555562cea <main.main_Doors+45>:    call   0x555555565948 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd3b8     93824996070328         ss     0x2b               43
  rcx 0xff               255                  * r11 0x3f800000         1065353216             ds     0x0                0
  rdx 0x555555905f08     93824996105992         r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x5555580432b0     93825037251248         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cef     <main.main_Doors+50>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475bfff, 0x0, 0x0, 0x0}, v2_double = {0x4475bfff, 0x0}, v16_int8 = {0xff, 0xbf, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475bfff, 0x0, 0x0, 0x0}, v2_int64 = {0x4475bfff, 0x0}, uint128 = 0x4475bfff}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4257fc18, 0x0, 0x0, 0x0}, v2_double = {0x4257fc18, 0x0}, v16_int8 = {0x18, 0xfc, 0x57, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4257fc18, 0x0, 0x0, 0x0}, v2_int64 = {0x4257fc18, 0x0}, uint128 = 0x4257fc18}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x5555558fd408` and is now `0x3f800000`. `rip` was `0x555555562cea` and is now `0x555555562cef`. The instruction is 5 bytes long (`e8 59 2c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 94 of 114, line 162: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x555555562cef <main.main_Doors+50>:    call   0x5555555644a7 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7                7                    * r11 0x7c7f             31871                  ds     0x0                0
* rdx 0x555555a3fad0     93824997391056         r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x55555803e970     93825037232496         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cf4     <main.main_Doors+55>   gs_base 0x0                0
* r8  0x7fffebd32010     140737149870096      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8081, 0x3f00, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8081, 0x3f00, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f008081, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f8000003f008081, 0x0}, v16_int8 = {0x81, 0x80, 0x0, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8081, 0x3f00, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f008081, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f8000003f008081, 0x0}, uint128 = 0x3f8000003f008081}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x16, 0x0, 0x16, 0x0, 0x16, 0x0, 0x16, 0x0}, v8_half = {0x16, 0x0, 0x16, 0x0, 0x16, 0x0, 0x16, 0x0}, v4_float = {0x16, 0x16, 0x16, 0x16}, v2_double = {0x1600000016, 0x1600000016}, v16_int8 = {0x16, 0x0, 0x0, 0x0, 0x16, 0x0, 0x0, 0x0, 0x16, 0x0, 0x0, 0x0, 0x16, 0x0, 0x0, 0x0}, v8_int16 = {0x16, 0x0, 0x16, 0x0, 0x16, 0x0, 0x16, 0x0}, v4_int32 = {0x16, 0x16, 0x16, 0x16}, v2_int64 = {0x1600000016, 0x1600000016}, uint128 = 0x16000000160000001600000016}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x689e, 0x4585, 0xaa94, 0x441c, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v8_half = {0x689e, 0x4585, 0xaa94, 0x441c, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_float = {0x4585689e, 0x441caa94, 0x3f8ba2e4, 0xbcba2e37}, v2_double = {0x441caa944585689e, 0xbcba2e373f8ba2e4}, v16_int8 = {0x9e, 0x68, 0x85, 0x45, 0x94, 0xaa, 0x1c, 0x44, 0xe4, 0xa2, 0x8b, 0x3f, 0x37, 0x2e, 0xba, 0xbc}, v8_int16 = {0x689e, 0x4585, 0xaa94, 0x441c, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_int32 = {0x4585689e, 0x441caa94, 0x3f8ba2e4, 0xbcba2e37}, v2_int64 = {0x441caa944585689e, 0xbcba2e373f8ba2e4}, uint128 = 0xbcba2e373f8ba2e4441caa944585689e}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x7fe5, 0x4589, 0xaa94, 0x441c, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v8_half = {0x7fe5, 0x4589, 0xaa94, 0x441c, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_float = {0x45897fe5, 0x441caa94, 0x3f8ba2e4, 0xbcba2e37}, v2_double = {0x441caa9445897fe5, 0xbcba2e373f8ba2e4}, v16_int8 = {0xe5, 0x7f, 0x89, 0x45, 0x94, 0xaa, 0x1c, 0x44, 0xe4, 0xa2, 0x8b, 0x3f, 0x37, 0x2e, 0xba, 0xbc}, v8_int16 = {0x7fe5, 0x4589, 0xaa94, 0x441c, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_int32 = {0x45897fe5, 0x441caa94, 0x3f8ba2e4, 0xbcba2e37}, v2_int64 = {0x441caa9445897fe5, 0xbcba2e373f8ba2e4}, uint128 = 0xbcba2e373f8ba2e4441caa9445897fe5}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x8081, 0x3f00, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x8081, 0x3f00, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x3f008081, 0x0, 0x3f800000, 0x0}, v2_double = {0x3f008081, 0x3f800000}, v16_int8 = {0x81, 0x80, 0x0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8081, 0x3f00, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x3f008081, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x3f008081, 0x3f800000}, uint128 = 0x3f800000000000003f008081}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x689e, 0x4585, 0xf051, 0x4473, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v8_half = {0x689e, 0x4585, 0xf051, 0x4473, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_float = {0x4585689e, 0x4473f051, 0x3f8ba2e4, 0xbcba2e37}, v2_double = {0x4473f0514585689e, 0xbcba2e373f8ba2e4}, v16_int8 = {0x9e, 0x68, 0x85, 0x45, 0x51, 0xf0, 0x73, 0x44, 0xe4, 0xa2, 0x8b, 0x3f, 0x37, 0x2e, 0xba, 0xbc}, v8_int16 = {0x689e, 0x4585, 0xf051, 0x4473, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_int32 = {0x4585689e, 0x4473f051, 0x3f8ba2e4, 0xbcba2e37}, v2_int64 = {0x4473f0514585689e, 0xbcba2e373f8ba2e4}, uint128 = 0xbcba2e373f8ba2e44473f0514585689e}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x4424, 0xbfff, 0x4475, 0x0, 0x4280, 0x0, 0x0}, v8_half = {0x0, 0x4424, 0xbfff, 0x4475, 0x0, 0x4280, 0x0, 0x0}, v4_float = {0x44240000, 0x4475bfff, 0x42800000, 0x0}, v2_double = {0x4475bfff44240000, 0x42800000}, v16_int8 = {0x0, 0x0, 0x24, 0x44, 0xff, 0xbf, 0x75, 0x44, 0x0, 0x0, 0x80, 0x42, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4424, 0xbfff, 0x4475, 0x0, 0x4280, 0x0, 0x0}, v4_int32 = {0x44240000, 0x4475bfff, 0x42800000, 0x0}, v2_int64 = {0x4475bfff44240000, 0x42800000}, uint128 = 0x428000004475bfff44240000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x4424, 0x0, 0x4424, 0x4001, 0x447a, 0x4001, 0x447a}, v8_half = {0x0, 0x4424, 0x0, 0x4424, 0x4001, 0x447a, 0x4001, 0x447a}, v4_float = {0x44240000, 0x44240000, 0x447a4001, 0x447a4001}, v2_double = {0x4424000044240000, 0x447a4001447a4001}, v16_int8 = {0x0, 0x0, 0x24, 0x44, 0x0, 0x0, 0x24, 0x44, 0x1, 0x40, 0x7a, 0x44, 0x1, 0x40, 0x7a, 0x44}, v8_int16 = {0x0, 0x4424, 0x0, 0x4424, 0x4001, 0x447a, 0x4001, 0x447a}, v4_int32 = {0x44240000, 0x44240000, 0x447a4001, 0x447a4001}, v2_int64 = {0x4424000044240000, 0x447a4001447a4001}, uint128 = 0x447a4001447a40014424000044240000}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f80000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f80000000000000, 0x0}, uint128 = 0x3f80000000000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905f08` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x555555905f08` and is now `0x555555a3fad0`. `rsi` was `0x5555580432b0` and is now `0x55555803e970`. `rdi` was `0x5555580432b0` and is now `0x7fffebd32010`. `r8` was `0x5555580a4b30` and is now `0x7fffebd32010`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd3b8` and is now `0x7fffebddc1c8`. `r11` was `0x3f800000` and is now `0x7c7f`. `rip` was `0x555555562cef` and is now `0x555555562cf4`. The instruction is 5 bytes long (`e8 b3 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 95 of 114, line 163: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562cf4 <main.main_Doors+55>:    call   0x5555555660ca <Stop_View>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cf9     <main.main_Doors+60>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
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
- **Registers:**  `rcx` was `0x7` and is now `0x7ffff5fde2c8`. `rdx` was `0x555555a3fad0` and is now `0x7ffff47a32cd`. `rsi` was `0x55555803e970` and is now `0xb44`. `r8` was `0x7fffebd32010` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x7c7f` and is now `0x555557956280`. `rip` was `0x555555562cf4` and is now `0x555555562cf9`. The instruction is 5 bytes long (`e8 d1 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 96 of 114, line 164: `call Draw_Weapon`

*the weapon in the hand*

```text
(gdb) x/i $rip
=> 0x555555562cf9 <main.main_Doors+60>:    call   0x555555566dbd <Draw_Weapon>
(gdb) nexti
(gdb) info registers
* rax 0x555555905f08     93824996105992         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887ffc     93824995590140         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd710     93824996071184         ds     0x0                0
* rdx 0x555555905f08     93824996105992         r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
* rdi 0x5555580432b0     93825037251248         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cfe     <main.main_Doors+65>   gs_base 0x0                0
* r8  0x5555580a4b30     93825037650736       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
```

- **What:** It calls a function that we did not write: `Draw_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x555555905f08`. `rcx` was `0x7ffff5fde2c8` and is now `0xff`. `rdx` was `0x7ffff47a32cd` and is now `0x555555905f08`. `rsi` was `0xb44` and is now `0x5555580432b0`. `rdi` was `0x7fffebd32010` and is now `0x5555580432b0`. `r8` was `0xb44` and is now `0x5555580a4b30`. `r10` was `0x7fffebddc1c8` and is now `0x555555887ffc`. `r11` was `0x555557956280` and is now `0x5555558fd710`. `rip` was `0x555555562cf9` and is now `0x555555562cfe`. The instruction is 5 bytes long (`e8 bf 40 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 97 of 114, line 165: `mov edx, [Health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x555555562cfe <main.main_Doors+65>:    mov    edx,DWORD PTR [rip+0x18234c]        # 0x5555556e5050
(gdb) x/4xb 0x5555556e5050
0x5555556e5050:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555887ffc     93824995590140         ss     0x2b               43
  rcx 0xff               255                    r11 0x5555558fd710     93824996071184         ds     0x0                0
* rdx 0x64               100                    r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x5555580432b0     93825037251248         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d04     <main.main_Doors+71>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e5050
0x5555556e5050:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e5050`. It copies 4 bytes from the memory at `[Health]` into `edx`. The number is 100 (in hex `0x64`). Before, `edx` held `0x55905f08`. That old number is gone now. The memory at `[Health]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555555905f08` and is now `0x64`. `rip` was `0x555555562cfe` and is now `0x555555562d04`. The instruction is 6 bytes long (`8b 15 4c 23 18 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e5050`: `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 98 of 114, line 166: `lea rdi, [Written]`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x555555562d04 <main.main_Doors+71>:    lea    rdi,[rip+0x184309]        # 0x5555556e7014
(gdb) stepi
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555887ffc     93824995590140         ss     0x2b               43
  rcx 0xff               255                    r11 0x5555558fd710     93824996071184         ds     0x0                0
  rdx 0x64               100                    r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e7014     93824993882132         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d0b     <main.main_Doors+78>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e7014` goes into `rdi`.
- **Registers:**  `rdi` was `0x5555580432b0` and is now `0x5555556e7014`. `rip` was `0x555555562d04` and is now `0x555555562d0b`. The instruction is 7 bytes long (`48 8d 3d 09 43 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 114, line 167: `lea rsi, [Form]`

*load address of the form*

```text
(gdb) x/i $rip
=> 0x555555562d0b <main.main_Doors+78>:    lea    rsi,[rip+0x17f350]        # 0x5555556e2062
(gdb) stepi
(gdb) info registers
  rax 0x555555905f08     93824996105992         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555887ffc     93824995590140         ss     0x2b               43
  rcx 0xff               255                    r11 0x5555558fd710     93824996071184         ds     0x0                0
  rdx 0x64               100                    r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x5555556e2062     93824993861730         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e7014     93824993882132         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d12     <main.main_Doors+85>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2062` goes into `rsi`. This is the address of `Form`.
- **Registers:**  `rsi` was `0x5555580432b0` and is now `0x5555556e2062`. `rip` was `0x555555562d0b` and is now `0x555555562d12`. The instruction is 7 bytes long (`48 8d 35 50 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 114, line 168: `call sprintf wrt ..plt`

*write the line into memory*

```text
(gdb) x/i $rip
=> 0x555555562d12 <main.main_Doors+85>:    call   0x55555555c480 <sprintf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x5555556e206b     93824993861739         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe630     140737488348720        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d17     <main.main_Doors+90>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xffff, 0xffff, 0xff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xffff, 0xff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffffff, 0xff0000ff, 0x0, 0x0}, v2_double = {0xff0000ffffffffff, 0x0}, v16_int8 = {0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xffff, 0xffff, 0xff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffffff, 0xff0000ff, 0x0, 0x0}, v2_int64 = {0xff0000ffffffffff, 0x0}, uint128 = 0xff0000ffffffffff}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xffff, 0xffff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffffff, 0xff00ffff, 0x0, 0x0}, v2_double = {0xff00ffffffffffff, 0x0}, v16_int8 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffffff, 0xff00ffff, 0x0, 0x0}, v2_int64 = {0xff00ffffffffffff, 0x0}, uint128 = 0xff00ffffffffffff}
```

- **What:** It calls a function that we did not write: `sprintf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905f08` and is now `0xa`. `rcx` was `0xff` and is now `0x0`. `rdx` was `0x64` and is now `0x0`. `rsi` was `0x5555556e2062` and is now `0x5555556e206b`. `rdi` was `0x5555556e7014` and is now `0x7fffffffe630`. `r8` was `0x5555580a4b30` and is now `0x0`. `r10` was `0x555555887ffc` and is now `0x1`. `r11` was `0x5555558fd710` and is now `0x0`. `rip` was `0x555555562d12` and is now `0x555555562d17`. The instruction is 5 bytes long (`e8 69 97 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 101 of 114, line 169: `lea rdi, [Written]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555562d17 <main.main_Doors+90>:    lea    rdi,[rip+0x1842f6]        # 0x5555556e7014
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x5555556e206b     93824993861739         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e7014     93824993882132         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d1e     <main.main_Doors+97>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e7014` goes into `rdi`.
- **Registers:**  `rdi` was `0x7fffffffe630` and is now `0x5555556e7014`. `rip` was `0x555555562d17` and is now `0x555555562d1e`. The instruction is 7 bytes long (`48 8d 3d f6 42 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 114, line 170: `mov esi, 20`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562d1e <main.main_Doors+97>:    mov    esi,0x14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e7014     93824993882132         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d23     <main.main_Doors+10…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It puts the number 20 (in hex `0x14`) into `esi`. That fills 4 bytes. Before, `esi` held `0x556e206b`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x5555556e206b` and is now `0x14`. `rip` was `0x555555562d1e` and is now `0x555555562d23`. The instruction is 5 bytes long (`be 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 114, line 171: `mov edx, 16`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562d23 <main.main_Doors+102>:    mov    edx,0x10
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x10               16                     r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e7014     93824993882132         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d28     <main.main_Doors+10…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It puts the number 16 (in hex `0x10`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x10`. `rip` was `0x555555562d23` and is now `0x555555562d28`. The instruction is 5 bytes long (`ba 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 114, line 172: `mov ecx, 20`

*load the size*

```text
(gdb) x/i $rip
=> 0x555555562d28 <main.main_Doors+107>:    mov    ecx,0x14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
* rcx 0x14               20                     r11 0x0                0                      ds     0x0                0
  rdx 0x10               16                     r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e7014     93824993882132         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d2d     <main.main_Doors+11…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It puts the number 20 (in hex `0x14`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x14`. `rip` was `0x555555562d28` and is now `0x555555562d2d`. The instruction is 5 bytes long (`b9 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 114, line 173: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562d2d <main.main_Doors+112>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x14               20                     r11 0x0                0                      ds     0x0                0
  rdx 0x10               16                     r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e7014     93824993882132         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d33     <main.main_Doors+11…   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x0` and is now `0xff88ff39`. `rip` was `0x555555562d2d` and is now `0x555555562d33`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 114, line 174: `call DrawText wrt ..plt`

*draw the text*

```text
(gdb) x/i $rip
=> 0x555555562d33 <main.main_Doors+118>:    call   0x555555635d20 <DrawText>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x555557971a50     93825030101584         cs     0x33               51
  rbx 0x0                0                    * r10 0xff88ff39         4287168313             ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x5555580419b0     93825037244848         r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905f08     93824996105992         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d38     <main.main_Doors+12…   gs_base 0x0                0
* r8  0x5555580a4b30     93825037650736       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42cc0000, 0x0, 0x0, 0x0}, v2_double = {0x42cc0000, 0x0}, v16_int8 = {0x0, 0x0, 0xcc, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42cc0000, 0x0, 0x0, 0x0}, v2_int64 = {0x42cc0000, 0x0}, uint128 = 0x42cc0000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41800000, 0x0, 0x0, 0x0}, v2_double = {0x41800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41800000, 0x0, 0x0, 0x0}, v2_int64 = {0x41800000, 0x0}, uint128 = 0x41800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe281, 0x0}, v16_int8 = {0x81, 0xe2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe281, 0x0}, uint128 = 0xbf7fe281}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3db00000, 0x0, 0x0, 0x0}, v2_double = {0x3db00000, 0x0}, v16_int8 = {0x0, 0x0, 0xb0, 0x3d, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3db00000, 0x0, 0x0, 0x0}, v2_int64 = {0x3db00000, 0x0}, uint128 = 0x3db00000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x42ac, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42ac, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42ac0000, 0x0, 0x0, 0x0}, v2_double = {0x42ac0000, 0x0}, v16_int8 = {0x0, 0x0, 0xac, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42ac, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42ac0000, 0x0, 0x0, 0x0}, v2_int64 = {0x42ac0000, 0x0}, uint128 = 0x42ac0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x42f0, 0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42f0, 0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42f00000, 0x41a00000, 0x0, 0x0}, v2_double = {0x41a0000042f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x42, 0x0, 0x0, 0xa0, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x42f0, 0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42f00000, 0x41a00000, 0x0, 0x0}, v2_int64 = {0x41a0000042f00000, 0x0}, uint128 = 0x41a0000042f00000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x42dc, 0x0, 0x4180, 0x0, 0x0, 0x0, 0x4180}, v8_half = {0x0, 0x42dc, 0x0, 0x4180, 0x0, 0x0, 0x0, 0x4180}, v4_float = {0x42dc0000, 0x41800000, 0x0, 0x41800000}, v2_double = {0x4180000042dc0000, 0x4180000000000000}, v16_int8 = {0x0, 0x0, 0xdc, 0x42, 0x0, 0x0, 0x80, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x41}, v8_int16 = {0x0, 0x42dc, 0x0, 0x4180, 0x0, 0x0, 0x0, 0x4180}, v4_int32 = {0x42dc0000, 0x41800000, 0x0, 0x41800000}, v2_int64 = {0x4180000042dc0000, 0x4180000000000000}, uint128 = 0x41800000000000004180000042dc0000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0}, v8_half = {0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0}, v4_float = {0x41a00000, 0x41a00000, 0x41a00000, 0x41a00000}, v2_double = {0x41a0000041a00000, 0x41a0000041a00000}, v16_int8 = {0x0, 0x0, 0xa0, 0x41, 0x0, 0x0, 0xa0, 0x41, 0x0, 0x0, 0xa0, 0x41, 0x0, 0x0, 0xa0, 0x41}, v8_int16 = {0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0, 0x0, 0x41a0}, v4_int32 = {0x41a00000, 0x41a00000, 0x41a00000, 0x41a00000}, v2_int64 = {0x41a0000041a00000, 0x41a0000041a00000}, uint128 = 0x41a0000041a0000041a0000041a00000}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x4120, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x4120, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x41200000, 0x0, 0x0}, v2_double = {0x4120000040a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0, 0x0, 0x20, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x40a0, 0x0, 0x4120, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x41200000, 0x0, 0x0}, v2_int64 = {0x4120000040a00000, 0x0}, uint128 = 0x4120000040a00000}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41200000, 0x0, 0x0, 0x0}, v2_double = {0x41200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41200000, 0x0, 0x0, 0x0}, v2_int64 = {0x41200000, 0x0}, uint128 = 0x41200000}
```

- **What:** It calls a function that we did not write: `DrawText wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rcx` was `0x14` and is now `0x0`. `rdx` was `0x10` and is now `0x5555580419b0`. `rsi` was `0x14` and is now `0x5555580432b0`. `rdi` was `0x5555556e7014` and is now `0x555555905f08`. `r8` was `0xff88ff39` and is now `0x5555580a4b30`. `r9` was `0x0` and is now `0x555557971a50`. `r10` was `0x1` and is now `0xff88ff39`. `rip` was `0x555555562d33` and is now `0x555555562d38`. The instruction is 5 bytes long (`e8 e8 2f 0d 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 114, line 175: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562d38 <main.main_Doors+123>:    call   0x555555564f94 <Show_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x19f2a            106282               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d3d     <main.main_Doors+12…   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xaddc, 0xc209, 0x2145, 0x3ff6, 0x121d, 0xcc59, 0xb551, 0x3ff6}, v8_half = {0xaddc, 0xc209, 0x2145, 0x3ff6, 0x121d, 0xcc59, 0xb551, 0x3ff6}, v4_float = {0xc209addc, 0x3ff62145, 0xcc59121d, 0x3ff6b551}, v2_double = {0x3ff62145c209addc, 0x3ff6b551cc59121d}, v16_int8 = {0xdc, 0xad, 0x9, 0xc2, 0x45, 0x21, 0xf6, 0x3f, 0x1d, 0x12, 0x59, 0xcc, 0x51, 0xb5, 0xf6, 0x3f}, v8_int16 = {0xaddc, 0xc209, 0x2145, 0x3ff6, 0x121d, 0xcc59, 0xb551, 0x3ff6}, v4_int32 = {0xc209addc, 0x3ff62145, 0xcc59121d, 0x3ff6b551}, v2_int64 = {0x3ff62145c209addc, 0x3ff6b551cc59121d}, uint128 = 0x3ff6b551cc59121d3ff62145c209addc}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x121d, 0xcc59, 0xb551, 0x3ff6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x121d, 0xcc59, 0xb551, 0x3ff6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xcc59121d, 0x3ff6b551, 0x0, 0x0}, v2_double = {0x3ff6b551cc59121d, 0x0}, v16_int8 = {0x1d, 0x12, 0x59, 0xcc, 0x51, 0xb5, 0xf6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x121d, 0xcc59, 0xb551, 0x3ff6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xcc59121d, 0x3ff6b551, 0x0, 0x0}, v2_int64 = {0x3ff6b551cc59121d, 0x0}, uint128 = 0x3ff6b551cc59121d}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xff65, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0xa}, v8_half = {0x0, 0xff65, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0xa}, v4_float = {0xff650000, 0xffffffff, 0x0, 0xa0000}, v2_double = {0xffffffffff650000, 0xa000000000000}, v16_int8 = {0x0, 0x0, 0x65, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xa, 0x0}, v8_int16 = {0x0, 0xff65, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0xa}, v4_int32 = {0xff650000, 0xffffffff, 0x0, 0xa0000}, v2_int64 = {0xffffffffff650000, 0xa000000000000}, uint128 = 0xa000000000000ffffffffff650000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1, 0xf80d, 0xffff, 0xffff, 0x0, 0xffec, 0x0, 0xfff6}, v8_half = {0x1, 0xf80d, 0xffff, 0xffff, 0x0, 0xffec, 0x0, 0xfff6}, v4_float = {0xf80d0001, 0xffffffff, 0xffec0000, 0xfff60000}, v2_double = {0xfffffffff80d0001, 0xfff60000ffec0000}, v16_int8 = {0x1, 0x0, 0xd, 0xf8, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xec, 0xff, 0x0, 0x0, 0xf6, 0xff}, v8_int16 = {0x1, 0xf80d, 0xffff, 0xffff, 0x0, 0xffec, 0x0, 0xfff6}, v4_int32 = {0xf80d0001, 0xffffffff, 0xffec0000, 0xfff60000}, v2_int64 = {0xfffffffff80d0001, 0xfff60000ffec0000}, uint128 = 0xfff60000ffec0000fffffffff80d0001}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0xf772, 0x6d7f, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xf772, 0x6d7f, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7720000, 0x6d7f, 0x0, 0x0}, v2_double = {0x6d7ff7720000, 0x0}, v16_int8 = {0x0, 0x0, 0x72, 0xf7, 0x7f, 0x6d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xf772, 0x6d7f, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7720000, 0x6d7f, 0x0, 0x0}, v2_int64 = {0x6d7ff7720000, 0x0}, uint128 = 0x6d7ff7720000}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x0, 0xffec, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xffec, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffec0000, 0x0, 0x0, 0x0}, v2_double = {0xffec0000, 0x0}, v16_int8 = {0x0, 0x0, 0xec, 0xff, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xffec, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffec0000, 0x0, 0x0, 0x0}, v2_int64 = {0xffec0000, 0x0}, uint128 = 0xffec0000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0x956, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x956, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x9560000, 0x0, 0x0, 0x0}, v2_double = {0x9560000, 0x0}, v16_int8 = {0x0, 0x0, 0x56, 0x9, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x956, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x9560000, 0x0, 0x0, 0x0}, v2_int64 = {0x9560000, 0x0}, uint128 = 0x9560000}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x6d80, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x6d80, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x6d80, 0x0, 0x0}, v2_double = {0x6d8000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x80, 0x6d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x6d80, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x6d80, 0x0, 0x0}, v2_int64 = {0x6d8000000000, 0x0}, uint128 = 0x6d8000000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x19f2a`. `rdx` was `0x5555580419b0` and is now `0x1`. `rsi` was `0x5555580432b0` and is now `0x0`. `rdi` was `0x555555905f08` and is now `0x55555596bd00`. `r8` was `0x5555580a4b30` and is now `0x0`. `r9` was `0x555557971a50` and is now `0x0`. `r10` was `0xff88ff39` and is now `0x0`. `r11` was `0x0` and is now `0x7ffff7d00740`. `rip` was `0x555555562d38` and is now `0x555555562d3d`. The instruction is 5 bytes long (`e8 57 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 108 of 114, line 176: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562d3d <main.main_Doors+128>:    jmp    0x555555562c6b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x19f2a            106282                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562c6b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562d3d` and is now `0x555555562c6b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. Type:

```bash
(gdb) tbreak *main+162
(gdb) continue
(gdb) set $eflags |= 0x40
(gdb) tbreak *main+370
(gdb) continue
```

#### Step 109 of 114, line 178: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562d42 <main.main_Close>:    call   0x555555564fa2 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555562d47
(gdb) continue
[LWP 106292 exited]
[LWP 106291 exited]
[LWP 106290 exited]
[LWP 106289 exited]
[LWP 106285 exited]
[LWP 106288 exited]
[LWP 106287 exited]
[LWP 106286 exited]
[LWP 106293 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928ac0     93824996248256         r12 0x7fffffffe898     140737488349336        es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d47     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe53c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe53c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffe53c, 0x7fff, 0x0, 0x0}, v2_double = {0x7fffffffe53c, 0x0}, v16_int8 = {0x3c, 0xe5, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe53c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffe53c, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7fffffffe53c, 0x0}, uint128 = 0x7fffffffe53c}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x94a0, 0x5597, 0x5555, 0x0, 0x99f0, 0x5597, 0x5555, 0x0}, v8_half = {0x94a0, 0x5597, 0x5555, 0x0, 0x99f0, 0x5597, 0x5555, 0x0}, v4_float = {0x559794a0, 0x5555, 0x559799f0, 0x5555}, v2_double = {0x5555559794a0, 0x5555559799f0}, v16_int8 = {0xa0, 0x94, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xf0, 0x99, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x94a0, 0x5597, 0x5555, 0x0, 0x99f0, 0x5597, 0x5555, 0x0}, v4_int32 = {0x559794a0, 0x5555, 0x559799f0, 0x5555}, v2_int64 = {0x5555559794a0, 0x5555559799f0}, uint128 = 0x5555559799f000005555559794a0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x9f40, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v8_half = {0x9f40, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_float = {0x55979f40, 0x5555, 0xf7fb66c0, 0x7fff}, v2_double = {0x555555979f40, 0x7ffff7fb66c0}, v16_int8 = {0x40, 0x9f, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x66, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x9f40, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_int32 = {0x55979f40, 0x5555, 0xf7fb66c0, 0x7fff}, v2_int64 = {0x555555979f40, 0x7ffff7fb66c0}, uint128 = 0x7ffff7fb66c00000555555979f40}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x24c0, 0x5597, 0x5555, 0x0, 0xace0, 0x5597, 0x5555, 0x0}, v8_half = {0x24c0, 0x5597, 0x5555, 0x0, 0xace0, 0x5597, 0x5555, 0x0}, v4_float = {0x559724c0, 0x5555, 0x5597ace0, 0x5555}, v2_double = {0x5555559724c0, 0x55555597ace0}, v16_int8 = {0xc0, 0x24, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xe0, 0xac, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x24c0, 0x5597, 0x5555, 0x0, 0xace0, 0x5597, 0x5555, 0x0}, v4_int32 = {0x559724c0, 0x5555, 0x5597ace0, 0x5555}, v2_int64 = {0x5555559724c0, 0x55555597ace0}, uint128 = 0x55555597ace000005555559724c0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v8_half = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v4_float = {0xf7fb6c10, 0x7fff, 0xf7ffdda0, 0x7fff}, v2_double = {0x7ffff7fb6c10, 0x7ffff7ffdda0}, v16_int8 = {0x10, 0x6c, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0xa0, 0xdd, 0xff, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v4_int32 = {0xf7fb6c10, 0x7fff, 0xf7ffdda0, 0x7fff}, v2_int64 = {0x7ffff7fb6c10, 0x7ffff7ffdda0}, uint128 = 0x7ffff7ffdda000007ffff7fb6c10}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0xb230, 0x5597, 0x5555, 0x0, 0xb890, 0x5597, 0x5555, 0x0}, v8_half = {0xb230, 0x5597, 0x5555, 0x0, 0xb890, 0x5597, 0x5555, 0x0}, v4_float = {0x5597b230, 0x5555, 0x5597b890, 0x5555}, v2_double = {0x55555597b230, 0x55555597b890}, v16_int8 = {0x30, 0xb2, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0x90, 0xb8, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0xb230, 0x5597, 0x5555, 0x0, 0xb890, 0x5597, 0x5555, 0x0}, v4_int32 = {0x5597b230, 0x5555, 0x5597b890, 0x5555}, v2_int64 = {0x55555597b230, 0x55555597b890}, uint128 = 0x55555597b890000055555597b230}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x24c0, 0x5597, 0x5555, 0x0, 0xace0, 0x5597, 0x5555, 0x0}, v8_half = {0x24c0, 0x5597, 0x5555, 0x0, 0xace0, 0x5597, 0x5555, 0x0}, v4_float = {0x559724c0, 0x5555, 0x5597ace0, 0x5555}, v2_double = {0x5555559724c0, 0x55555597ace0}, v16_int8 = {0xc0, 0x24, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xe0, 0xac, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x24c0, 0x5597, 0x5555, 0x0, 0xace0, 0x5597, 0x5555, 0x0}, v4_int32 = {0x559724c0, 0x5555, 0x5597ace0, 0x5555}, v2_int64 = {0x5555559724c0, 0x55555597ace0}, uint128 = 0x55555597ace000005555559724c0}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x9f40, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v8_half = {0x9f40, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_float = {0x55979f40, 0x5555, 0xf7fb66c0, 0x7fff}, v2_double = {0x555555979f40, 0x7ffff7fb66c0}, v16_int8 = {0x40, 0x9f, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x66, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x9f40, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_int32 = {0x55979f40, 0x5555, 0xf7fb66c0, 0x7fff}, v2_int64 = {0x555555979f40, 0x7ffff7fb66c0}, uint128 = 0x7ffff7fb66c00000555555979f40}
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x19f2a` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928ac0`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x55555596bd00` and is now `0x3`. `r10` was `0x5b` and is now `0x0`. `rip` was `0x555555562d42` and is now `0x555555562d47`. The instruction is 5 bytes long (`e8 5b 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 110 of 114, line 180: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562d47 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928ac0     93824996248256         r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562d49     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562d47` and is now `0x555555562d49`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 114, line 181: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562d49 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928ac0     93824996248256         r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe768     0x7fffffffe768       * rip    0x555555562d4d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe768:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe778:    0x00007fffffffe898    0x00000001ffffe8a8
0x7fffffffe788:    0x0000555555562bd0    0x00007fffffffe7c0
0x7fffffffe798:    0x00007ffff7ab3eff    0x0000000000000000
```

- **What:** `rsp` held `0x7fffffffe760`. The processor calculates 0x7fffffffe760 + 8 = 0x7fffffffe768 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe760` and is now `0x7fffffffe768`. `rip` was `0x555555562d49` and is now `0x555555562d4d`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 112 of 114, line 182: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562d4d <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928ac0     93824996248256         r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe770     0x7fffffffe770       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
0x7fffffffe7a0:    0x0000000000000000    0xc360d3158a0f88f2
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe768` and is now `0x7fffffffe770`. `rip` was `0x555555562d4d` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe768`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+230
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 113 of 114, line 149: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562cb6 <main.main_Next+75>:    je     0x555555562cbd <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cb8     <main.main_Next+77>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562cb6` and is now `0x555555562cb8`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 114, line 150: `call Use_Hand`

*use what is in front*

```text
(gdb) x/i $rip
=> 0x555555562cb8 <main.main_Next+77>:    call   0x555555563233 <Use_Hand>
(gdb) tbreak *$rip+5
Temporary breakpoint 6 at 0x555555562cbd
(gdb) continue
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe898     140737488349336        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x5555579795c0     93825030133184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe810     0x7fffffffe810         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe760     0x7fffffffe760       * rip    0x555555562cbd     <main.main_Doors>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe760:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe770:    0x0000000000000001    0x00007fffffffe898
0x7fffffffe780:    0x00000001ffffe8a8    0x0000555555562bd0
0x7fffffffe790:    0x00007fffffffe7c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x0, 0x0, 0x0}, v2_double = {0x40000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x0, 0x0, 0x0}, v2_int64 = {0x40000000, 0x0}, uint128 = 0x40000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x22, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x22, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42900022, 0x0, 0x0, 0x0}, v2_double = {0x42900022, 0x0}, v16_int8 = {0x22, 0x0, 0x90, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x22, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42900022, 0x0, 0x0, 0x0}, v2_int64 = {0x42900022, 0x0}, uint128 = 0x42900022}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43740000, 0x0, 0x0, 0x0}, v2_double = {0x43740000, 0x0}, v16_int8 = {0x0, 0x0, 0x74, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43740000, 0x0, 0x0, 0x0}, v2_int64 = {0x43740000, 0x0}, uint128 = 0x43740000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44120000, 0x0, 0x0, 0x0}, v2_double = {0x44120000, 0x0}, v16_int8 = {0x0, 0x0, 0x12, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44120000, 0x0, 0x0, 0x0}, v2_int64 = {0x44120000, 0x0}, uint128 = 0x44120000}
```

- **What:** It calls a function that we did not write: `Use_Hand`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x45` and is now `0x5555579795c0`. `rip` was `0x555555562cb8` and is now `0x555555562cbd`. The instruction is 5 bytes long (`e8 76 05 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 53 to 114 of the 114 steps of `fight`.** You find all of them in the extra book [65-enemy.pdf](../textbook/steps/65-enemy.pdf).

---

## More Programs

The extra book [65-enemy.pdf](../textbook/steps/65-enemy.pdf) shows the steps of the other programs of this chapter, too: `broken` (112), `crowd` (157), `fixed` (114), `immortal` (116), `slow` (132), `states` (110).

[Back to Week 94](WEEK094.md)
